import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ads_service.dart';
import '../../core/audio/recorder_service.dart';
import '../../core/audio/tts_service.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/content.dart';
import '../../core/state/access.dart';
import '../../core/state/app_state.dart';

class LessonPage extends ConsumerStatefulWidget {
  const LessonPage({super.key, required this.lessonId});
  final String lessonId;

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  bool _recording = false;
  String? _busyItem;
  bool _autoplayed = false;

  @override
  void dispose() {
    TtsService.instance.stop();
    RecorderService.instance.stopPlayback();
    super.dispose();
  }

  Future<void> _listen(Item item) async {
    final ok = await TtsService.instance.speak(item.en);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('ttsUnavailable'))));
    }
  }

  Future<void> _record(Item item) async {
    if (_recording) {
      await RecorderService.instance.stop();
      setState(() {
        _recording = false;
        _busyItem = null;
      });
      return;
    }
    final started = await RecorderService.instance.start();
    if (!started) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('micDenied'))));
      }
      return;
    }
    setState(() {
      _recording = true;
      _busyItem = item.id;
    });
  }

  Future<void> _playMine() async {
    if (!RecorderService.instance.hasRecording) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('noRecordingYet'))));
      return;
    }
    await RecorderService.instance.playMine();
  }

  Future<void> _compare(Item item) async {
    if (!RecorderService.instance.hasRecording) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('noRecordingYet'))));
      return;
    }
    await _listen(item);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await RecorderService.instance.playMine();
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);
    final pro = ref.watch(billingProvider).pro;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: course.maybeWhen(
          data: (c) {
            final l = c.lessonOf(widget.lessonId);
            return Text(isAr ? l.titleAr : l.titleEn);
          },
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: course.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final lesson = c.lessonOf(widget.lessonId);
          final (section, _) = c.whereIs(lesson.items.first.id);
          final unlocked = progress.unlockedItems.toSet();
          if (!_autoplayed && progress.autoPlay) {
            _autoplayed = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _listen(lesson.items.first);
            });
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Text(lesson.goalAr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant, height: 1.5)),
              const SizedBox(height: 16),
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('tip'),
                                style: theme.textTheme.labelMedium
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(lesson.tipAr,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(height: 1.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('dialogue'),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final item in lesson.items.where((i) => i.isDialogue))
                _ItemCard(
                  item: item,
                  open: Access.itemOpen(section, lesson, item,
                      pro: pro, unlockedItems: unlocked),
                  learned: progress.learnedIds.contains(item.id),
                  saved: progress.savedIds.contains(item.id),
                  showPron: progress.showPron,
                  recording: _recording && _busyItem == item.id,
                  onListen: () => _listen(item),
                  onRecord: () => _record(item),
                  onPlayMine: _playMine,
                  onCompare: () => _compare(item),
                  onSave: () => ref
                      .read(progressProvider.notifier)
                      .toggleSaved(item.id),
                  onLearned: () => ref
                      .read(progressProvider.notifier)
                      .markLearned(item.id),
                ),
              const SizedBox(height: 12),
              Text(context.tr('phrases'),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final item in lesson.items.where((i) => !i.isDialogue))
                _ItemCard(
                  item: item,
                  open: Access.itemOpen(section, lesson, item,
                      pro: pro, unlockedItems: unlocked),
                  learned: progress.learnedIds.contains(item.id),
                  saved: progress.savedIds.contains(item.id),
                  showPron: progress.showPron,
                  recording: _recording && _busyItem == item.id,
                  onListen: () => _listen(item),
                  onRecord: () => _record(item),
                  onPlayMine: _playMine,
                  onCompare: () => _compare(item),
                  onSave: () => ref
                      .read(progressProvider.notifier)
                      .toggleSaved(item.id),
                  onLearned: () => ref
                      .read(progressProvider.notifier)
                      .markLearned(item.id),
                ),
              const SizedBox(height: 20),
              _RewardGate(course: c, progress: progress, pro: pro),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(progressProvider.notifier)
                      .markLessonDone(lesson.id);
                  await AdsService.instance.showInterstitialAtBreak();
                  if (context.mounted) context.pop();
                },
                child: Text(context.tr('lessonDone')),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.open,
    required this.learned,
    required this.saved,
    required this.showPron,
    required this.recording,
    required this.onListen,
    required this.onRecord,
    required this.onPlayMine,
    required this.onCompare,
    required this.onSave,
    required this.onLearned,
  });

  final Item item;
  final bool open;
  final bool learned;
  final bool saved;
  final bool showPron;
  final bool recording;
  final VoidCallback onListen;
  final VoidCallback onRecord;
  final VoidCallback onPlayMine;
  final VoidCallback onCompare;
  final VoidCallback onSave;
  final VoidCallback onLearned;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!open) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.lock_outline,
                    color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.tr('locked'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.spk.isNotEmpty)
                Text(item.spk == 'A' ? 'A' : 'B',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.primary)),
              Text(item.en,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(item.ar, style: theme.textTheme.bodyMedium),
              if (showPron) ...[
                const SizedBox(height: 2),
                Text(item.pron,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 2,
                children: [
                  IconButton(
                    tooltip: context.tr('listen'),
                    onPressed: onListen,
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                  IconButton(
                    tooltip: recording
                        ? context.tr('stopRecord')
                        : context.tr('record'),
                    onPressed: onRecord,
                    icon: Icon(recording ? Icons.stop_circle : Icons.mic_none,
                        color: recording ? theme.colorScheme.error : null),
                  ),
                  IconButton(
                    tooltip: context.tr('playYours'),
                    onPressed: onPlayMine,
                    icon: const Icon(Icons.play_circle_outline),
                  ),
                  IconButton(
                    tooltip: context.tr('compare'),
                    onPressed: onCompare,
                    icon: const Icon(Icons.compare_arrows),
                  ),
                  IconButton(
                    tooltip: saved ? context.tr('unsave') : context.tr('save'),
                    onPressed: onSave,
                    icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  ),
                  TextButton.icon(
                    onPressed: onLearned,
                    icon: Icon(
                        learned ? Icons.check_circle : Icons.check_circle_outline,
                        size: 18),
                    label: Text(learned
                        ? context.tr('learned')
                        : context.tr('markLearned')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rewarded unlock, shown before the free items run out.
class _RewardGate extends ConsumerWidget {
  const _RewardGate({
    required this.course,
    required this.progress,
    required this.pro,
  });

  final Course course;
  final ProgressData progress;
  final bool pro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pro) return const SizedBox.shrink();
    final next = Access.nextRewardItems(course,
        pro: pro, unlockedItems: progress.unlockedItems.toSet());
    if (next.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('rewardTitle'),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
                context.tr('rewardBody', {'n': '${AppConfig.rewardItems}'}),
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () async {
                if (!AdsService.instance.rewardedReady) {
                  context.push('/paywall');
                  return;
                }
                final earned =
                    await AdsService.instance.showRewarded(onReward: () {});
                if (earned) {
                  await ref
                      .read(progressProvider.notifier)
                      .unlockItems(next);
                }
              },
              icon: const Icon(Icons.play_circle_outline),
              label: Text(context.tr('rewardWatch')),
            ),
          ],
        ),
      ),
    );
  }
}
