import 'package:flutter_test/flutter_test.dart';
import 'package:spokenenglish/core/state/srs.dart';

void main() {
  final now = DateTime(2027, 1, 2);

  test('a new item is due the day it is learned', () {
    final s = startReview(now);
    expect(s.isDue(now), isTrue);
    expect(s.due, '2027-01-02');
  });

  test('remembered items come back later each time, capped at 60 days', () {
    var s = startReview(now);
    s = afterReview(s, true, now);
    expect(s.intervalDays, 1);
    expect(s.due, '2027-01-03');
    s = afterReview(s, true, now);
    expect(s.intervalDays, 2);
    s = afterReview(s, true, now);
    expect(s.intervalDays, 4);
    for (var i = 0; i < 10; i++) {
      s = afterReview(s, true, now);
    }
    expect(s.intervalDays, 60);
  });

  test('a forgotten item returns tomorrow', () {
    var s = afterReview(startReview(now), true, now);
    s = afterReview(s, false, now);
    expect(s.intervalDays, 1);
    expect(s.due, '2027-01-03');
  });

  test('due list is ordered by due date and honours the limit', () {
    final states = {
      'b': ReviewState(intervalDays: 1, due: '2027-01-02'),
      'a': ReviewState(intervalDays: 1, due: '2026-12-30'),
      'c': ReviewState(intervalDays: 4, due: '2027-01-10'),
    };
    expect(dueItemIds(states, now), ['a', 'b']);
    expect(dueItemIds(states, now, limit: 1), ['a']);
  });
}
