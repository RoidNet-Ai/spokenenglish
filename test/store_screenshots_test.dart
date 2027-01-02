// Store frames, rendered from the app itself.
//
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
//
// Writes 1080x1920 PNGs to store/screenshots/<lang>/ and the same files into
// fastlane/metadata/android/<lang>/images/phoneScreenshots/. Skipped in a
// normal run so the suite stays fast and no test depends on a font file.
//
// Every frame is a real screen with real progress in it: no empty lists, no
// placeholder rows, and one language per frame.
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
import 'package:spokenenglish/features/home/home_page.dart';
import 'package:spokenenglish/features/lesson/lesson_page.dart';
import 'package:spokenenglish/features/review/review_page.dart';
import 'package:spokenenglish/features/section/section_page.dart';
import 'package:spokenenglish/features/settings/settings_page.dart';

ThemeData _withArabic(ThemeData base) {
  const fallback = ['NotoSansArabic'];
  TextStyle? withFallback(TextStyle? s) =>
      s?.copyWith(fontFamilyFallback: fallback);
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamilyFallback: fallback),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStateProperty.all(
            withFallback(const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: base.outlinedButtonTheme.style?.copyWith(
        textStyle: WidgetStateProperty.all(withFallback(const TextStyle(fontSize: 15))),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: withFallback(const TextStyle(fontSize: 15)),
      ),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      labelTextStyle: WidgetStateProperty.all(
          withFallback(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle: withFallback(base.chipTheme.labelStyle),
    ),
  );
}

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

  Future<SharedPreferences> progressPrefs(String lang) async {
    final learned = <String>[];
    for (final l in course.sections.first.lessons) {
      for (final i in l.items) {
        learned.add(i.id);
      }
    }
    final reviews = <String, dynamic>{};
    for (final id in learned.take(6)) {
      reviews[id] = ReviewState(intervalDays: 1, due: ymd(DateTime.now())).toJson();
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
    return SharedPreferences.getInstance();
  }

  testWidgets('store frames', (t) async {
    if (!enabled) {
      expect(enabled, isFalse);
      return;
    }
    t.view.devicePixelRatio = 3.0;
    t.view.physicalSize = const Size(1080, 1920);
    addTearDown(t.view.reset);

    final frames = <String, Widget Function()>{
      '01_home': () => const HomePage(),
      '02_section': () => SectionPage(sectionId: course.sections.first.id),
      '03_lesson': () =>
          LessonPage(lessonId: course.sections.first.lessons.first.id),
      '04_review': () => const ReviewPage(),
      '05_settings': () => const SettingsPage(),
      '06_lesson_phrases': () =>
          LessonPage(lessonId: course.sections.first.lessons[1].id),
    };

    for (final lang in ['ar', 'en']) {
      final prefs = await progressPrefs(lang);
      for (final entry in frames.entries) {
        final container = ProviderContainer(overrides: [
          prefsProvider.overrideWithValue(prefs),
          courseProvider.overrideWith((ref) => course),
        ]);
        addTearDown(container.dispose);
        final key = GlobalKey();
        await t.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: Locale(lang),
            supportedLocales: kAppLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: _withArabic(AppTheme.build(Brightness.light)),
            home: RepaintBoundary(
              key: key,
              child: entry.value(),
            ),
          ),
        ));
        await t.pump(const Duration(milliseconds: 300));
        await t.pump(const Duration(milliseconds: 300));
        await t.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary
              .toImage(pixelRatio: 1080 / boundary.size.width);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final path = 'store/screenshots/$lang/${entry.key}.png';
          final file = File(path)..createSync(recursive: true);
          file.writeAsBytesSync(data!.buffer.asUint8List());
          final lane =
              'fastlane/metadata/android/$lang/images/phoneScreenshots/${entry.key}.png';
          File(lane)
            ..createSync(recursive: true)
            ..writeAsBytesSync(data.buffer.asUint8List());
        });
      }
    }
    expect(File('store/screenshots/ar/01_home.png').existsSync(), isTrue);
    expect(File('store/screenshots/en/01_home.png').existsSync(), isTrue);
  });
}
