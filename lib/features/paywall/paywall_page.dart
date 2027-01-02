import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import 'plan_list.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(billingProvider);
    final theme = Theme.of(context);
    final plans = billing.plans;
    final selected = _selected ??
        (plans.isEmpty
            ? null
            : plans.firstWhere(
                (p) => p.identifier == 'pro_yearly',
                orElse: () => plans.first,
              ).identifier);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => _close(),
            child: Text(context.tr('paywallClose')),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Icon(Icons.workspace_premium,
                        size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(context.tr('paywallTitle'),
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(context.tr('paywallSub'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5)),
                    const SizedBox(height: 20),
                    if (plans.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(context.tr('plansUnavailable')),
                        ),
                      )
                    else
                      PlanList(
                        plans: plans,
                        selected: selected,
                        onSelect: (id) => setState(() => _selected = id),
                      ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () async {
                        final ok =
                            await ref.read(billingProvider.notifier).restore();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(ok
                                ? context.tr('proActive')
                                : context.tr('purchaseFailed'))));
                      },
                      child: Text(context.tr('restore')),
                    ),
                  ],
                ),
              ),
              if (plans.isNotEmpty)
                FilledButton(
                  onPressed: billing.loading
                      ? null
                      : () async {
                          final plan = plans.firstWhere(
                              (p) => p.identifier == selected);
                          final ok = await ref
                              .read(billingProvider.notifier)
                              .buy(plan.package);
                          if (!context.mounted) return;
                          if (ok) {
                            await ref
                                .read(progressProvider.notifier)
                                .markPaywallShown();
                            if (context.mounted) context.go('/learn');
                          }
                        },
                  child: Text(context.tr('paywallCta')),
                ),
              if (billing.error == 'purchase')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(context.tr('purchaseFailed'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Closing the paywall shows the discount at once, as the order asks.
  Future<void> _close() async {
    await ref.read(progressProvider.notifier).markPaywallShown();
    if (mounted) context.go('/discount');
  }
}
