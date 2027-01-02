import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import 'plan_list.dart';

/// The one-time discount shown when the first paywall is closed. Closing this
/// page goes home, never back into the paywall.
class DiscountPage extends ConsumerStatefulWidget {
  const DiscountPage({super.key});

  @override
  ConsumerState<DiscountPage> createState() => _DiscountPageState();
}

class _DiscountPageState extends ConsumerState<DiscountPage> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(billingProvider);
    final theme = Theme.of(context);
    final plans = billing.discountPlans;
    if (plans.isEmpty && !billing.loading) {
      // Nothing discounted is configured: closing is the only honest action.
      final router = GoRouter.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        router.go('/learn');
      });
    }
    final selected = _selected ?? (plans.isEmpty ? null : plans.first.identifier);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () async {
              final router = GoRouter.of(context);
              await ref.read(progressProvider.notifier).markDiscountOffered();
              router.go('/learn');
            },
            child: Text(context.tr('discountClose')),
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
                    Icon(Icons.local_offer,
                        size: 52, color: theme.colorScheme.tertiary),
                    const SizedBox(height: 16),
                    Text(context.tr('discountTitle'),
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(context.tr('discountSub'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5)),
                    const SizedBox(height: 20),
                    if (plans.isNotEmpty)
                      PlanList(
                        plans: plans,
                        selected: selected,
                        onSelect: (id) => setState(() => _selected = id),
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
                          if (!ok || !context.mounted) return;
                          await ref
                              .read(progressProvider.notifier)
                              .markDiscountOffered();
                          if (context.mounted) context.go('/learn');
                        },
                  child: Text(context.tr('paywallCta')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
