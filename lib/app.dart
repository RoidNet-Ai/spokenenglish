import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/ads_service.dart';
import 'core/ads/banner_ad_bar.dart';
import 'core/billing/billing.dart';
import 'core/l10n/strings.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/about/disclaimer_page.dart';
import 'features/home/home_page.dart';
import 'features/lesson/lesson_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/discount_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/review/review_page.dart';
import 'features/section/section_page.dart';
import 'features/settings/settings_page.dart';

const kAppLocales = <Locale>[Locale('en'), Locale('ar')];

/// The app's router. Public so a test can put the app back on its first
/// screen between passes; nothing in the app writes to it from outside.
final appRouter = GoRouter(
  initialLocation: '/learn',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/learn', builder: (_, _) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/review', builder: (_, _) => const ReviewPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ]),
      ],
    ),
    GoRoute(
      path: '/section/:id',
      builder: (_, state) => SectionPage(sectionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/lesson/:id',
      builder: (_, state) => LessonPage(lessonId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(path: '/disclaimer', builder: (_, _) => const DisclaimerPage()),
    GoRoute(path: '/paywall', builder: (_, _) => const PaywallPage()),
    GoRoute(path: '/discount', builder: (_, _) => const DiscountPage()),
  ],
);

class SpokenEnglishApp extends ConsumerStatefulWidget {
  const SpokenEnglishApp({super.key});

  @override
  ConsumerState<SpokenEnglishApp> createState() => _SpokenEnglishAppState();
}

class _SpokenEnglishAppState extends ConsumerState<SpokenEnglishApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.init();
      AdsService.instance.setPro(ref.read(billingProvider).pro);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      AdsService.instance.appPaused();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      final billing = ref.read(billingProvider);
      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      final onPaywall = path == '/paywall' || path == '/discount';
      AdsService.instance.appResumed(suppress: billing.pro || onPaywall);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    AdsService.instance.setPro(billing.pro);
    final mode = switch (progress.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp.router(
      routerConfig: appRouter,
      onGenerateTitle: (ctx) => ctx.tr('appName'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: mode,
      locale: progress.localeCode == 'system'
          ? null
          : Locale(progress.localeCode),
      supportedLocales: kAppLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => _FirstRunGate(child: child!),
    );
  }
}

/// Onboarding, then the notice, then the one paywall after setup.
class _FirstRunGate extends ConsumerWidget {
  const _FirstRunGate({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      if (!progress.onboarded) {
        if (path != '/onboarding') appRouter.go('/onboarding');
        return;
      }
      if (!progress.disclaimerAccepted) {
        if (path != '/disclaimer' && path != '/onboarding') {
          appRouter.go('/disclaimer');
        }
        return;
      }
      if (!progress.firstPaywallShown &&
          path != '/paywall' &&
          path != '/discount' &&
          path != '/disclaimer') {
        appRouter.go('/paywall');
      }
    });
    return child;
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  DateTime? _lastBack;
  StatefulNavigationShell get shell => widget.shell;

  /// Back from a tab goes home first; from home the first press warns in both
  /// languages and the second within two seconds leaves.
  void _onBack() {
    if (shell.currentIndex != 0) {
      shell.goBranch(0);
      return;
    }
    final now = DateTime.now();
    if (_lastBack != null &&
        now.difference(_lastBack!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    final arabic = const Locale('ar');
    final ar = Strings('ar').t('pressBackAgain');
    final en = Strings('en').t('pressBackAgain');
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(isArabic ? '$ar\n$en' : '$en\n$ar',
            textDirection:
                isArabic ? TextDirection.rtl : TextDirection.ltr),
      ));
    assert(arabic.languageCode == 'ar');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onBack();
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BannerAdBar(),
            NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.forum_outlined),
                  selectedIcon: const Icon(Icons.forum),
                  label: context.tr('tabLearn'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.repeat_outlined),
                  selectedIcon: const Icon(Icons.repeat),
                  label: context.tr('tabReview'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: context.tr('tabSettings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
