import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';

/// Plan rows shared by the paywall and the discount page. Every price string
/// comes from the store product; the app never writes one.
class PlanList extends StatelessWidget {
  const PlanList({
    super.key,
    required this.plans,
    required this.selected,
    required this.onSelect,
  });

  final List<Plan> plans;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final plan in plans)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelect(plan.identifier),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: plan.identifier == selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    width: plan.identifier == selected ? 2 : 1,
                  ),
                  color: plan.identifier == selected
                      ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      plan.identifier == selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr(plan.titleKey),
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(_note(context, plan),
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(plan.price,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// A trial is mentioned only when the store product really carries one.
  String _note(BuildContext context, Plan plan) {
    if (plan.identifier == AppConfig.productLifetime) {
      return context.tr('lifetimeNote');
    }
    if (plan.trialDays > 0) {
      return context.tr('trialNote',
          {'n': '${plan.trialDays}', 'price': plan.price});
    }
    return context.tr('renewNote', {'price': plan.price});
  }
}
