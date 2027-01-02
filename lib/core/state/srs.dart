/// Spaced review for the phrases a learner has finished.
///
/// Deliberately simple and honest: an item comes back after 1 day, then after
/// a longer gap each time it is remembered, and back to 1 day when it is not.
/// Nothing here claims to measure pronunciation or to grade speech.
library;

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class ReviewState {
  const ReviewState({this.intervalDays = 0, this.due = '', this.reps = 0});

  factory ReviewState.fromJson(Map<String, dynamic> j) => ReviewState(
        intervalDays: j['intervalDays'] as int? ?? 0,
        due: j['due'] as String? ?? '',
        reps: j['reps'] as int? ?? 0,
      );

  final int intervalDays;
  final String due; // yyyy-mm-dd, local
  final int reps;

  Map<String, dynamic> toJson() =>
      {'intervalDays': intervalDays, 'due': due, 'reps': reps};

  /// Due today or earlier, or never reviewed.
  bool isDue(DateTime now) => due.isEmpty || due.compareTo(ymd(now)) <= 0;
}

ReviewState startReview(DateTime now) =>
    ReviewState(intervalDays: 0, due: ymd(now), reps: 0);

/// remembered -> longer gap (1, 2, 4, 8, 16, 30, 60 days); forgotten -> tomorrow.
ReviewState afterReview(ReviewState s, bool remembered, DateTime now) {
  if (!remembered) {
    return ReviewState(
      intervalDays: 1,
      due: ymd(now.add(const Duration(days: 1))),
      reps: s.reps,
    );
  }
  final next = s.intervalDays <= 0 ? 1 : (s.intervalDays * 2).clamp(1, 60);
  return ReviewState(
    intervalDays: next,
    due: ymd(now.add(Duration(days: next))),
    reps: s.reps + 1,
  );
}

/// The items to review now, oldest due date first, at most [limit].
List<String> dueItemIds(Map<String, ReviewState> states, DateTime now,
    {int limit = 20}) {
  final due = states.entries.where((e) => e.value.isDue(now)).toList()
    ..sort((a, b) => a.value.due.compareTo(b.value.due));
  return [for (final e in due.take(limit)) e.key];
}
