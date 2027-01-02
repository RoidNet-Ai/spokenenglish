// Store frames, rendered from the running app itself.
//
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
//
// The app is started exactly as a learner starts it (same router, same shell,
// same theme), the frames are taken by walking it, and each one is written to
// store/screenshots/<lang>/ and fastlane/metadata/android/<lang>/images/.
// Skipped in a normal run: a store frame must never be a side effect of the
// suite, and the harness needs a font the app itself does not ship.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spokenenglish/app.dart';
import 'package:spokenenglish/core/models/content.dart';
import 'package:spokenenglish/core/state/app_state.dart';
import 'package:spokenenglish/core/state/srs.dart';
import 'package:spokenenglish/core/theme/app_theme.dart';

void main() {
  final enabled = Platform.environment['STORE_SHOTS'] != null;
  final course =
      parseCourse(File('assets/content/course.json').readAsStringSync());

  setUpAll(() async {
    if (!enabled) return;
    Future<ByteData> bytes(String path) =>
        Future.value(File(path).readAsBytesSync().buffer.asByteData());
    await (FontLoader('Roboto')
          ..addFont(bytes('test/fonts/Roboto-Regular.ttf'))
          ..addFont(bytes('test/fonts/Roboto-Medium.ttf'))
          ..addFont(bytes('test/fonts/Roboto-Bold.ttf')))
        .load();
    await (FontLoader('NotoSansArabic')
          ..addFont(bytes('test/fonts/NotoSansArabic.ttf')))
        .load();
    final icons = File(
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(bytes(icons.path))).load();
    }
  });

  Future<void> writeShot(WidgetTester t, GlobalKey key, String path,
      {double width = 1080}) async {
    await t.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image =
          await boundary.toImage(pixelRatio: width / boundary.size.width);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('store frames', (t) async {
    if (!enabled) {
      expect(enabled, isFalse);
      return;
    }
    AppTheme.captureFontFallback = const ['NotoSansArabic'];
    addTearDown(t.view.reset);

    // Google Play wants 1080x1920; the App Store wants the 6.7-inch size, so the
    // same six screens are rendered twice rather than upscaled once.
    const sizes = {
      'play': Size(1080, 1920),
      'apple': Size(1290, 2796),
    };
    const widths = {
      'play': 1080.0,
      'apple': 1290.0,
    };

    for (final sizeEntry in sizes.entries) {
      final set = sizeEntry.key;
      t.view.devicePixelRatio = 3.0;
      t.view.physicalSize = sizeEntry.value;
    for (final lang in ['ar', 'en']) {
      final learned = <String>[];
      for (final l in course.sections.first.lessons) {
        for (final i in l.items) {
          learned.add(i.id);
        }
      }
      final reviews = <String, dynamic>{};
      for (final id in learned.take(6)) {
        reviews[id] =
            ReviewState(intervalDays: 1, due: ymd(DateTime.now())).toJson();
      }
      SharedPreferences.setMockInitialValues({
        'spokenenglish_progress_v2': jsonEncode({
          'onboarded': true,
          'disclaimerAccepted': true,
          'firstPaywallShown': true,
          'localeCode': lang,
          'showPron': true,
          'autoPlay': false,
          'streakDays': 4,
          'lastActiveDay': ymd(DateTime.now()),
          'learnedIds': learned,
          'doneIds': [course.sections.first.lessons.first.id],
          'reviews': reviews,
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        courseProvider.overrideWith((ref) => course),
      ]);
      addTearDown(container.dispose);

      final key = GlobalKey();
      await t.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(key: key, child: const SpokenEnglishApp()),
      ));
      await t.pumpAndSettle();
      // The mock preferences instance is shared between passes, so the language
      // is set through the app itself rather than through the stored value.
      appRouter.go('/learn');
      await t.pumpAndSettle();
      await container.read(progressProvider.notifier).setLocale(lang);
      await t.pumpAndSettle();

      // 1. Home, with the plan and the situation list.
      await writeShot(t, key, 'store/$set/$lang/01_home.png',
          width: widths[set]!);

      // 2. The first situation.
      final sectionTile = find
          .text(lang == 'ar'
              ? course.sections.first.titleAr
              : course.sections.first.titleEn)
          .first;
      await t.ensureVisible(sectionTile);
      await t.pumpAndSettle();
      await t.tap(sectionTile);
      await t.pumpAndSettle();
      await writeShot(t, key, 'store/$set/$lang/02_section.png',
          width: widths[set]!);

      // 3. The first lesson: dialogue, meaning, pronunciation, the action row.
      final lessonTile = find
          .text(lang == 'ar'
              ? course.sections.first.lessons.first.titleAr
              : course.sections.first.lessons.first.titleEn)
          .first;
      await t.ensureVisible(lessonTile);
      await t.pumpAndSettle();
      await t.tap(lessonTile);
      await t.pumpAndSettle();
      await writeShot(t, key, 'store/$set/$lang/03_lesson.png',
          width: widths[set]!);

      // 4. The same lesson scrolled to the phrases.
      await t.drag(find.byType(ListView).first, const Offset(0, -700));
      await t.pumpAndSettle();
      await writeShot(t, key, 'store/$set/$lang/04_phrases.png',
          width: widths[set]!);

      // Back to the shell, then the review tab.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.repeat_outlined));
      await t.pumpAndSettle();
      // A review frame with the meaning showing: the point of the screen is the
      // line, its meaning and how it sounds, not an empty card.
      final reveal =
          find.text(lang == 'ar' ? 'أظهر المعنى' : 'Show the meaning');
      if (reveal.evaluate().isNotEmpty) {
        await t.tap(reveal.first);
        await t.pumpAndSettle();
      }
      await writeShot(t, key, 'store/$set/$lang/05_review.png',
          width: widths[set]!);

      // 6. Settings.
      await t.tap(find.byIcon(Icons.settings_outlined));
      await t.pumpAndSettle();
      await writeShot(t, key, 'store/$set/$lang/06_settings.png',
          width: widths[set]!);

      for (final name in [
        '01_home',
        '02_section',
        '03_lesson',
        '04_phrases',
        '05_review',
        '06_settings'
      ]) {
        if (set == 'play') {
          File('fastlane/metadata/android/$lang/images/phoneScreenshots/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(
                File('store/play/$lang/$name.png').readAsBytesSync());
        }
      }
    }
    }
    expect(File('store/play/ar/01_home.png').existsSync(), isTrue);
    expect(File('store/play/en/06_settings.png').existsSync(), isTrue);
    expect(File('store/apple/ar/06_settings.png').existsSync(), isTrue);
  });
}
