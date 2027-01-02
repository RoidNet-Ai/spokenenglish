import '../config/app_config.dart';
import '../models/content.dart';

/// The free-tier rule, in one place so the UI and the tests cannot disagree.
///
/// Free: 35% of each section's items, capped at 100 items per section, counted
/// in course order. A rewarded ad opens ten more items, or the next whole
/// lesson; Pro opens everything.
class Access {
  Access._();

  static int freeQuota(Section s) {
    final share = (s.itemCount * AppConfig.freeSharePerSection).floor();
    return share > AppConfig.freeCapPerSection
        ? AppConfig.freeCapPerSection
        : share;
  }

  /// Position of an item inside its section, counted in course order.
  static int indexInSection(Section s, String itemId) {
    var n = 0;
    for (final l in s.lessons) {
      for (final i in l.items) {
        if (i.id == itemId) return n;
        n++;
      }
    }
    return -1;
  }

  static bool itemFree(Section s, String itemId) {
    final index = indexInSection(s, itemId);
    return index >= 0 && index < freeQuota(s);
  }

  /// A lesson is open when any of its items is open.
  static bool lessonOpen(
    Section s,
    Lesson lesson, {
    required bool pro,
    required Set<String> unlockedItems,
  }) =>
      lesson.items.any(
          (i) => itemOpen(s, lesson, i, pro: pro, unlockedItems: unlockedItems));

  static bool itemOpen(
    Section s,
    Lesson lesson,
    Item item, {
    required bool pro,
    required Set<String> unlockedItems,
  }) {
    if (pro) return true;
    if (unlockedItems.contains(item.id)) return true;
    return itemFree(s, item.id);
  }

  /// The next [AppConfig.rewardItems] locked items, in course order. A reward
  /// opens exactly that many, never more and never a whole section.
  static List<String> nextRewardItems(
    Course course, {
    required bool pro,
    required Set<String> unlockedItems,
    int count = AppConfig.rewardItems,
  }) {
    final out = <String>[];
    if (pro) return out;
    for (final s in course.sections) {
      for (final l in s.lessons) {
        for (final i in l.items) {
          if (out.length >= count) return out;
          if (!itemOpen(s, l, i, pro: false, unlockedItems: unlockedItems)) {
            out.add(i.id);
          }
        }
      }
    }
    return out;
  }
}
