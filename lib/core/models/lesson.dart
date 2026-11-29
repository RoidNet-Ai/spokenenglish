import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Phrase {
  const Phrase({required this.en, required this.hi, required this.pron});

  factory Phrase.fromJson(Map<String, dynamic> j) => Phrase(
        en: j['en'] as String,
        hi: j['hi'] as String,
        pron: j['pron'] as String,
      );

  final String en;
  final String hi;
  final String pron;
}

class GrammarNote {
  const GrammarNote({required this.point, required this.explainHi});

  factory GrammarNote.fromJson(Map<String, dynamic> j) => GrammarNote(
        point: j['point'] as String,
        explainHi: j['explain_hi'] as String,
      );

  final String point;
  final String explainHi;
}

class LessonQuiz {
  const LessonQuiz({required this.q, required this.choices, required this.ans});

  factory LessonQuiz.fromJson(Map<String, dynamic> j) => LessonQuiz(
        q: j['q'] as String,
        choices: (j['choices'] as List).cast<String>(),
        ans: j['ans'] as int,
      );

  final String q;
  final List<String> choices;
  final int ans;
}

class Lesson {
  Lesson({
    required this.id,
    required this.unit,
    required this.title,
    required this.phrases,
    required this.grammar,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        unit: j['unit'] as String,
        title: j['title'] as String,
        phrases: (j['phrases'] as List)
            .cast<Map<String, dynamic>>()
            .map(Phrase.fromJson)
            .toList(),
        grammar: GrammarNote.fromJson(j['grammar'] as Map<String, dynamic>),
        quiz: (j['quiz'] as List)
            .cast<Map<String, dynamic>>()
            .map(LessonQuiz.fromJson)
            .toList(),
      );

  final String id;
  final String unit;
  final String title;
  final List<Phrase> phrases;
  final GrammarNote grammar;
  final List<LessonQuiz> quiz;

  /// Zero-based position in the course, filled after loading.
  int index = 0;
}

class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.titleEn,
    required this.titleHi,
  });

  factory CourseUnit.fromJson(Map<String, dynamic> j) => CourseUnit(
        id: j['id'] as String,
        titleEn: j['title_en'] as String,
        titleHi: j['title_hi'] as String,
      );

  final String id;
  final String titleEn;
  final String titleHi;
}

class Course {
  const Course({required this.units, required this.lessons});

  final List<CourseUnit> units;
  final List<Lesson> lessons;

  List<Lesson> lessonsOf(String unitId) =>
      lessons.where((l) => l.unit == unitId).toList();
}

final courseProvider = FutureProvider<Course>((ref) async {
  final raw = await rootBundle.loadString('assets/lessons/lessons.json');
  final j = json.decode(raw) as Map<String, dynamic>;
  final lessons = (j['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .map(Lesson.fromJson)
      .toList();
  for (var i = 0; i < lessons.length; i++) {
    lessons[i].index = i;
  }
  final units = (j['units'] as List)
      .cast<Map<String, dynamic>>()
      .map(CourseUnit.fromJson)
      .toList();
  return Course(units: units, lessons: lessons);
});
