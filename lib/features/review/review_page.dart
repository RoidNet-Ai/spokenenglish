import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/tts_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/content.dart';
import '../../core/state/app_state.dart';
import '../../core/state/srs.dart';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  int _index = 0;
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reviewTitle'))),
      body: course.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final due = dueItemIds(progress.reviews, DateTime.now());
          if (due.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(context.tr('reviewEmpty'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ),
            );
          }
          final index = _index.clamp(0, due.length - 1);
          final item = c.itemOf(due[index]);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    context.tr('reviewDue', {'n': '${due.length - index}'}),
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(item.en,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 16),
                          if (_revealed) ...[
                            Text(item.ar,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(item.pron,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ],
                          const SizedBox(height: 20),
                          IconButton.filledTonal(
                            onPressed: () =>
                                TtsService.instance.speak(item.en),
                            icon: const Icon(Icons.volume_up_outlined),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!_revealed)
                  FilledButton(
                    onPressed: () => setState(() => _revealed = true),
                    child: Text(context.tr('reviewShow')),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _answer(c, item, false),
                          child: Text(context.tr('reviewForgot')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _answer(c, item, true),
                          child: Text(context.tr('reviewRemembered')),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _answer(Course c, Item item, bool remembered) async {
    await ref.read(progressProvider.notifier).reviewItem(item.id, remembered);
    if (!mounted) return;
    final remaining =
        dueItemIds(ref.read(progressProvider).reviews, DateTime.now());
    setState(() {
      _revealed = false;
      _index = remaining.isEmpty ? 0 : (_index + 1).clamp(0, remaining.length - 1);
    });
  }
}
