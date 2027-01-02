import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

class DisclaimerPage extends ConsumerWidget {
  const DisclaimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('disclaimerTitle'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Text(context.tr('disclaimerBody'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(height: 1.6)),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  await ref.read(progressProvider.notifier).acceptDisclaimer();
                  if (context.mounted) context.go('/paywall');
                },
                child: Text(context.tr('disclaimerAccept')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
