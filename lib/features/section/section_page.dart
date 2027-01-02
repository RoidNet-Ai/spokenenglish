import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/content.dart';
import '../../core/state/access.dart';
import '../../core/state/app_state.dart';

class SectionPage extends ConsumerWidget {
  const SectionPage({super.key, required this.sectionId});
  final String sectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);
    final pro = ref.watch(billingProvider).pro;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: course.maybeWhen(
          data: (c) {
            final s = c.sectionOf(sectionId);
            return Text(isAr ? s.titleAr : s.titleEn);
          },
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: course.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final section = c.sectionOf(sectionId);
          final unlocked = progress.unlockedItems.toSet();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(section.descAr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 20),
              for (final lesson in section.lessons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LessonTile(
                    section: section,
                    lesson: lesson,
                    progress: progress,
                    pro: pro,
                    unlocked: unlocked,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.section,
    required this.lesson,
    required this.progress,
    required this.pro,
    required this.unlocked,
  });

  final Section section;
  final Lesson lesson;
  final ProgressData progress;
  final bool pro;
  final Set<String> unlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final open = Access.lessonOpen(section, lesson, pro: pro, unlockedItems: unlocked);
    final learned =
        lesson.items.where((i) => progress.learnedIds.contains(i.id)).length;
    final done = progress.doneIds.contains(lesson.id);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: done
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          child: done
              ? Icon(Icons.check, color: theme.colorScheme.onPrimary)
              : Icon(open ? Icons.play_arrow : Icons.lock_outline,
                  color: theme.colorScheme.onSurfaceVariant),
        ),
        title: Text(isAr ? lesson.titleAr : lesson.titleEn,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${context.tr('lessonItems', {'n': '${lesson.items.length}'})} · $learned',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: Icon(open ? Icons.chevron_right : Icons.lock_outline,
            color: theme.colorScheme.onSurfaceVariant),
        onTap: open ? () => context.push('/lesson/${lesson.id}') : null,
      ),
    );
  }
}
