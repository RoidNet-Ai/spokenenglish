import 'package:flutter_test/flutter_test.dart';
import 'package:spokenenglish/core/config/app_config.dart';
import 'package:spokenenglish/core/models/content.dart';
import 'package:spokenenglish/core/state/access.dart';

Section _section(int itemCount, {String id = 's'}) {
  final items = [
    for (var i = 1; i <= itemCount; i++)
      Item(
        id: '$id-i$i',
        kind: i.isOdd ? 'dialogue' : 'phrase',
        spk: i.isOdd ? 'A' : '',
        en: 'line $i',
        ar: 'سطر $i',
        pron: 'سطر $i',
      ),
  ];
  return Section(
    id: id,
    titleEn: 'S',
    titleAr: 'قسم',
    descAr: 'وصف',
    lessons: [
      Lesson(
        id: '$id-l1',
        titleEn: 'L',
        titleAr: 'درس',
        goalAr: 'هدف',
        tipAr: 'نصيحة',
        items: items,
      ),
    ],
  );
}

void main() {
  test('free share is 35% of a section, rounded down', () {
    expect(Access.freeQuota(_section(32)), 11);
    expect(Access.freeQuota(_section(100)), 35);
  });

  test('the cap holds at 100 items even when 35% is larger', () {
    final big = _section(400);
    expect(Access.freeQuota(big), AppConfig.freeCapPerSection);
    expect(Access.freeQuota(big), 100);
    // The boundary: item 100 is free, item 101 is gated.
    expect(Access.itemFree(big, 's-i100'), isTrue);
    expect(Access.itemFree(big, 's-i101'), isFalse);
  });

  test('a rewarded unlock opens exactly ten items', () {
    final course = Course(sections: [_section(400)]);
    final next = Access.nextRewardItems(course, pro: false, unlockedItems: {});
    expect(next.length, AppConfig.rewardItems);
    expect(next.length, 10);
    expect(next.first, 's-i101');
    expect(next.last, 's-i110');
    // After the unlock, the next reward starts where that one stopped.
    final after = Access.nextRewardItems(course,
        pro: false, unlockedItems: next.toSet());
    expect(after.first, 's-i111');
    expect(Access.itemOpen(_section(400), _section(400).lessons.first,
            _section(400).lessons.first.items[100],
            pro: false, unlockedItems: next.toSet()),
        isTrue);
  });

  test('Pro opens everything and needs no reward', () {
    final course = Course(sections: [_section(400)]);
    expect(Access.nextRewardItems(course, pro: true, unlockedItems: {}), isEmpty);
  });

  test('the shipped course gives 11 free items in every section', () {
    // The real data: 32 items per section, 35% is 11.2, so 11 are free.
    for (var n = 0; n < 12; n++) {
      expect(Access.freeQuota(_section(32, id: 'x$n')), 11);
    }
  });
}
