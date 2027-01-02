import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spokenenglish/app.dart';
import 'package:spokenenglish/core/models/content.dart';
import 'package:spokenenglish/core/state/app_state.dart';

/// The Android back button, as the order describes it: from home the first
/// press warns in Arabic and English and stays, the second within two seconds
/// leaves; from another tab it goes home first.
void main() {
  Future<Widget> app({String locale = 'ar'}) async {
    SharedPreferences.setMockInitialValues({
      'spokenenglish_progress_v2': jsonEncode({
        'onboarded': true,
        'disclaimerAccepted': true,
        'firstPaywallShown': true,
        'localeCode': locale,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final course =
        parseCourse(File('assets/content/course.json').readAsStringSync());
    return ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        courseProvider.overrideWith((ref) => course),
      ],
      child: const SpokenEnglishApp(),
    );
  }

  testWidgets('first back warns in both languages and stays', (t) async {
    await t.pumpWidget(await app());
    await t.pumpAndSettle();

    await t.binding.handlePopRoute();
    await t.pump();

    final snack = find.byType(SnackBar);
    expect(snack, findsOneWidget);
    final text = t.widget<Text>(
      find.descendant(of: snack, matching: find.byType(Text)).first,
    );
    expect(text.data, contains('اضغط رجوع مرة أخرى للخروج'));
    expect(text.data, contains('Press back again to exit'));
    // Still on the app, not popped.
    expect(find.byType(SpokenEnglishApp), findsOneWidget);
  });

  testWidgets('back from another tab goes home first', (t) async {
    await t.pumpWidget(await app());
    await t.pumpAndSettle();

    await t.tap(find.byIcon(Icons.settings_outlined));
    await t.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();

    // Home again, and no exit warning.
    expect(find.text('المواقف'), findsWidgets);
    expect(find.byType(SnackBar), findsNothing);
  });
}
