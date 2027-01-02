import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spokenenglish/core/models/content.dart';

/// The course itself: what the app ships, checked without the UI.
void main() {
  final raw = File('assets/content/course.json').readAsStringSync();
  final doc = jsonDecode(raw) as Map<String, dynamic>;
  final sections = (doc['sections'] as List)
      .cast<Map<String, dynamic>>()
      .map(Section.fromJson)
      .toList();

  test('the course has the shape the app promises', () {
    expect(sections.length, 12);
    expect(sections.fold<int>(0, (n, s) => n + s.lessons.length), 48);
    expect(sections.fold<int>(0, (n, s) => n + s.itemCount), 384);
    expect(doc['totals']['items'], 384);
  });

  test('every id is unique and every field is filled', () {
    final ids = <String>{};
    for (final s in sections) {
      expect(s.titleAr, isNotEmpty);
      expect(s.descAr, isNotEmpty);
      for (final l in s.lessons) {
        expect(ids.add(l.id), isTrue, reason: 'duplicate lesson ${l.id}');
        expect(l.goalAr.length, greaterThan(20), reason: l.id);
        expect(l.tipAr.length, greaterThan(20), reason: l.id);
        expect(l.items.length, 8, reason: '${l.id} has ${l.items.length}');
        final english = <String>{};
        for (final i in l.items) {
          expect(ids.add(i.id), isTrue, reason: 'duplicate item ${i.id}');
          expect(english.add(i.en), isTrue, reason: 'repeated line ${i.en}');
          expect(i.en.trim(), isNotEmpty, reason: i.id);
          expect(i.ar.trim(), isNotEmpty, reason: i.id);
          expect(i.pron.trim(), isNotEmpty, reason: i.id);
        }
      }
    }
  });

  test('every item carries a real Arabic pronunciation guide', () {
    // A machine transliteration would be Latin letters or empty. Ours is
    // Arabic script, with no Arabic-Indic digits: 0-9 everywhere.
    final arabic = RegExp(r'[\u0600-\u06FF]');
    final arabicDigit = RegExp(r'[\u0660-\u0669\u06F0-\u06F9]');
    final latin = RegExp(r'[A-Za-z]');
    for (final s in sections) {
      for (final l in s.lessons) {
        for (final i in l.items) {
          expect(arabic.hasMatch(i.pron), isTrue,
              reason: '${i.id} pronunciation is not Arabic script');
          expect(latin.hasMatch(i.pron), isFalse,
              reason: '${i.id} pronunciation still holds Latin letters');
          expect(arabicDigit.hasMatch(i.pron), isFalse,
              reason: '${i.id} pronunciation holds Arabic-Indic digits');
          expect(arabicDigit.hasMatch(i.ar), isFalse,
              reason: '${i.id} meaning holds Arabic-Indic digits');
        }
      }
    }
  });

  test('each lesson has both dialogue lines and phrases', () {
    for (final s in sections) {
      for (final l in s.lessons) {
        expect(l.items.where((i) => i.isDialogue).length, 4, reason: l.id);
        expect(l.items.where((i) => !i.isDialogue).length, 4, reason: l.id);
        for (final d in l.items.where((i) => i.isDialogue)) {
          expect(['A', 'B'], contains(d.spk), reason: d.id);
        }
      }
    }
  });
}
