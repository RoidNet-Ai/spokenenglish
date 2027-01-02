import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One thing the learner says: a line of a dialogue or a single phrase.
class Item {
  const Item({
    required this.id,
    required this.kind,
    required this.spk,
    required this.en,
    required this.ar,
    required this.pron,
  });

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as String,
        kind: j['kind'] as String,
        spk: j['spk'] as String? ?? '',
        en: j['en'] as String,
        ar: j['ar'] as String,
        pron: j['pron'] as String,
      );

  final String id;
  final String kind; // dialogue | phrase
  final String spk; // A | B, empty for a phrase
  final String en;
  final String ar;
  final String pron;

  bool get isDialogue => kind == 'dialogue';
}

class Lesson {
  Lesson({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.goalAr,
    required this.tipAr,
    required this.items,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        goalAr: j['goal_ar'] as String,
        tipAr: j['tip_ar'] as String,
        items: (j['items'] as List)
            .cast<Map<String, dynamic>>()
            .map(Item.fromJson)
            .toList(),
      );

  final String id;
  final String titleEn;
  final String titleAr;
  final String goalAr;
  final String tipAr;
  final List<Item> items;
}

class Section {
  Section({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.descAr,
    required this.lessons,
  });

  factory Section.fromJson(Map<String, dynamic> j) => Section(
        id: j['id'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        descAr: j['desc_ar'] as String,
        lessons: (j['lessons'] as List)
            .cast<Map<String, dynamic>>()
            .map(Lesson.fromJson)
            .toList(),
      );

  final String id;
  final String titleEn;
  final String titleAr;
  final String descAr;
  final List<Lesson> lessons;

  int get itemCount => lessons.fold(0, (n, l) => n + l.items.length);
}

class Course {
  Course({required this.sections});

  final List<Section> sections;

  List<Lesson> get lessons =>
      [for (final s in sections) ...s.lessons];

  int get itemCount => sections.fold(0, (n, s) => n + s.itemCount);

  Section sectionOf(String sectionId) =>
      sections.firstWhere((s) => s.id == sectionId);

  Lesson lessonOf(String lessonId) =>
      lessons.firstWhere((l) => l.id == lessonId);

  Item itemOf(String itemId) {
    for (final l in lessons) {
      for (final i in l.items) {
        if (i.id == itemId) return i;
      }
    }
    throw StateError('unknown item $itemId');
  }

  /// The lesson an item belongs to, and the section it sits in.
  (Section, Lesson) whereIs(String itemId) {
    for (final s in sections) {
      for (final l in s.lessons) {
        for (final i in l.items) {
          if (i.id == itemId) return (s, l);
        }
      }
    }
    throw StateError('unknown item $itemId');
  }
}

/// Parses the shipped course. Kept free of I/O so a test can read the same
/// file from disk and check exactly what the app loads.
Course parseCourse(String raw) {
  final j = json.decode(raw) as Map<String, dynamic>;
  return Course(
    sections: (j['sections'] as List)
        .cast<Map<String, dynamic>>()
        .map(Section.fromJson)
        .toList(),
  );
}

final courseProvider = FutureProvider<Course>((ref) async =>
    parseCourse(await rootBundle.loadString('assets/content/course.json')));
