import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/native_ad_card.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/content.dart';
import '../../core/state/access.dart';
import '../../core/state/app_state.dart';
import '../../core/state/srs.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);
    final pro = ref.watch(billingProvider).pro;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          if (progress.streakDays > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Chip(
                avatar: const Icon(Icons.local_fire_department, size: 18),
                label: Text(
                    context.tr('homeStreak', {'n': '${progress.streakDays}'})),
              ),
            ),
        ],
      ),
      body: course.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final due = dueItemIds(progress.reviews, DateTime.now()).length;
          final next = _nextLesson(c, progress, pro);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(context.tr('homeGreeting'),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _PlanCard(due: due, lesson: next),
              const SizedBox(height: 20),
              Text(context.tr('homeSections'),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (var i = 0; i < c.sections.length; i++) ...[
                _SectionTile(
                  section: c.sections[i],
                  progress: progress,
                  pro: pro,
                ),
                if (i == 1) const NativeAdCard(),
              ],
            ],
          );
        },
      ),
    );
  }

  Lesson? _nextLesson(Course c, ProgressData p, bool pro) {
    for (final s in c.sections) {
      for (final l in s.lessons) {
        if (p.doneIds.contains(l.id)) continue;
        if (!Access.lessonOpen(s, l, pro: pro, unlockedItems: p.unlockedItems.toSet())) {
          continue;
        }
        return l;
      }
    }
    return null;
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.due, required this.lesson});
  final int due;
  final Lesson? lesson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(context.tr('homePlanTitle'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            Text(context.tr('homePlanSub', {'n': '${due == 0 ? 5 : due}'}),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: due == 0
                        ? null
                        : () => context.go('/review'),
                    icon: const Icon(Icons.repeat, size: 18),
                    label: Text(context.tr('tabReview')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: lesson == null
                        ? null
                        : () => context.push('/lesson/${lesson!.id}'),
                    child: Text(context.tr('homePlanStart')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.section,
    required this.progress,
    required this.pro,
  });
  final Section section;
  final ProgressData progress;
  final bool pro;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final learned =
        section.lessons.expand((l) => l.items).where((i) => progress.learnedIds.contains(i.id)).length;
    final ratio = section.itemCount == 0 ? 0.0 : learned / section.itemCount;
    final open = section.lessons.any((l) => Access.lessonOpen(section, l,
        pro: pro, unlockedItems: progress.unlockedItems.toSet()));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push('/section/${section.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text('$learned',
                      style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isAr ? section.titleAr : section.titleEn,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('homeItems', {'n': '${section.itemCount}'}),
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  open ? Icons.chevron_right : Icons.lock_outline,
                  color: open
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
