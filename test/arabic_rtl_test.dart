// Arabic UI check: switching to Arabic re-renders the shell and is right-to-left.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spokenenglish/app.dart';
import 'package:spokenenglish/core/models/content.dart';
import 'package:spokenenglish/core/state/app_state.dart';

void main() {
  testWidgets('Arabic UI is right-to-left', (t) async {
    SharedPreferences.setMockInitialValues({
      'spokenenglish_progress_v2': jsonEncode({
        'onboarded': true,
        'disclaimerAccepted': true,
        'firstPaywallShown': true,
        'localeCode': 'en',
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final course =
        parseCourse(File('assets/content/course.json').readAsStringSync());
    final container = ProviderContainer(overrides: [
      prefsProvider.overrideWithValue(prefs),
      courseProvider.overrideWith((ref) => course),
    ]);
    addTearDown(container.dispose);
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const SpokenEnglishApp(),
    ));
    await t.pumpAndSettle();

    await container.read(progressProvider.notifier).setLocale('ar');
    await t.pumpAndSettle();

    expect(find.text('التعلّم'), findsWidgets);
    expect(find.text('المراجعة'), findsWidgets);
    expect(Directionality.of(t.element(find.text('التعلّم').first)),
        TextDirection.rtl);
  });
}
