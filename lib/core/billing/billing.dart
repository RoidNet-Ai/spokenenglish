import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/app_config.dart';
import '../state/app_state.dart';

/// RevenueCat keys are passed at build time (`RC_ANDROID_KEY`, `RC_IOS_KEY`).
/// Without a key for this platform billing stays off, nothing is gated and no
/// paywall is shown, so a build with no key never locks a learner out.
class BillingConfig {
  BillingConfig._();

  static const String androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const String iosKey = String.fromEnvironment('RC_IOS_KEY');

  /// Entitlement configured in RevenueCat.
  static const String entitlement = 'pro';

  /// The discounted offer shown when the first paywall is closed.
  static const String discountOffering = 'welcome';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }
}

/// One purchasable plan, as the store describes it. The price text always comes
/// from the store; the app never writes one.
class Plan {
  const Plan({
    required this.identifier,
    required this.package,
    required this.titleKey,
    required this.period,
  });

  final String identifier;
  final Package package;
  final String titleKey;
  final String period;

  String get price => package.storeProduct.priceString;

  /// Days of free trial the store product actually carries, 0 when none.
  int get trialDays {
    final intro = package.storeProduct.introductoryPrice;
    if (intro == null) return 0;
    final units = intro.periodNumberOfUnits;
    return switch (intro.periodUnit) {
      PeriodUnit.day => units,
      PeriodUnit.week => units * 7,
      PeriodUnit.month => units * 30,
      PeriodUnit.year => units * 365,
      PeriodUnit.unknown => 0,
    };
  }
}

class BillingState {
  const BillingState({
    this.configured = false,
    this.pro = false,
    this.plans = const <Plan>[],
    this.discountPlans = const <Plan>[],
    this.loading = false,
    this.error,
  });

  final bool configured;
  final bool pro;
  final List<Plan> plans;
  final List<Plan> discountPlans;
  final bool loading;
  final String? error;

  /// True when free-tier limits and paywalls apply.
  bool get gating => configured && !pro;

  BillingState copyWith({
    bool? configured,
    bool? pro,
    List<Plan>? plans,
    List<Plan>? discountPlans,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      BillingState(
        configured: configured ?? this.configured,
        pro: pro ?? this.pro,
        plans: plans ?? this.plans,
        discountPlans: discountPlans ?? this.discountPlans,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

class BillingNotifier extends Notifier<BillingState> {
  static const _proKey = 'pro_cached';

  static const List<String> _order = [
    AppConfig.productWeekly,
    AppConfig.productMonthly,
    AppConfig.productYearly,
    AppConfig.productLifetime,
  ];

  static const Map<String, String> _titles = {
    AppConfig.productWeekly: 'planWeekly',
    AppConfig.productMonthly: 'planMonthly',
    AppConfig.productYearly: 'planYearly',
    AppConfig.productLifetime: 'planLifetime',
  };

  @override
  BillingState build() {
    final prefs = ref.watch(prefsProvider);
    Future.microtask(_init);
    return BillingState(pro: prefs.getBool(_proKey) ?? false);
  }

  Future<void> _init() async {
    final key = BillingConfig.apiKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      state = state.copyWith(configured: true);
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
      await refreshOfferings();
    } catch (_) {
      state = state.copyWith(error: 'init');
    }
  }

  void _apply(CustomerInfo info) {
    final pro = info.entitlements.active.containsKey(BillingConfig.entitlement);
    ref.read(prefsProvider).setBool(_proKey, pro);
    state = state.copyWith(pro: pro);
  }

  List<Plan> _plansOf(Offering? offering) {
    if (offering == null) return const [];
    final plans = <Plan>[];
    for (final id in _order) {
      for (final p in offering.availablePackages) {
        if (p.storeProduct.identifier == id) {
          plans.add(Plan(
            identifier: id,
            package: p,
            titleKey: _titles[id] ?? 'planMonthly',
            period: id,
          ));
        }
      }
    }
    return plans;
  }

  Future<void> refreshOfferings() async {
    if (!state.configured) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final offerings = await Purchases.getOfferings();
      state = state.copyWith(
        plans: _plansOf(offerings.current),
        discountPlans: _plansOf(offerings.all[BillingConfig.discountOffering]),
        loading: false,
      );
    } catch (_) {
      state = state.copyWith(loading: false, error: 'offerings');
    }
  }

  Future<bool> buy(Package package) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      state = state.copyWith(
        loading: false,
        error: code == PurchasesErrorCode.purchaseCancelledError
            ? null
            : 'purchase',
      );
      return false;
    }
  }

  Future<bool> restore() async {
    if (!state.configured) return false;
    state = state.copyWith(loading: true, clearError: true);
    try {
      _apply(await Purchases.restorePurchases());
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException {
      state = state.copyWith(loading: false, error: 'restore');
      return false;
    }
  }
}

final billingProvider =
    NotifierProvider<BillingNotifier, BillingState>(BillingNotifier.new);
