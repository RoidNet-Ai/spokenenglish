// Arabic UI check: switching to Arabic re-renders the shell and is right-to-left.
// Screenshot: AR_SHOT=1 flutter test test/arabic_rtl_test.dart (writes /tmp/ar_shots).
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
import 'package:spokenenglish/core/state/app_state.dart';

void main() {
  testWidgets('Arabic UI is right-to-left', (t) async {
    final shot = Platform.environment['AR_SHOT'] != null;
    if (shot) {
      final noto = Platform.environment['FONT_DIR'] ?? '/usr/share/fonts/truetype/noto';
      final l = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(File('$noto/NotoKufiArabic-Regular.ttf').readAsBytesSync())))
        ..addFont(Future.value(ByteData.sublistView(File('$noto/NotoSans-Regular.ttf').readAsBytesSync())));
      await l.load();
    }
    SharedPreferences.setMockInitialValues({
      'angrezi_progress_v1': jsonEncode({
        'onboarded': true,
        'disclaimerAccepted': true,
        'localeCode': 'en',
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final key = GlobalKey();
    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(key: key, child: const SpokenEnglishApp()),
    ));
    await t.pump(const Duration(seconds: 1));
    await container.read(progressProvider.notifier).setLocale('ar');
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('الدروس'), findsWidgets);
    expect(find.text('المحفوظة'), findsWidgets);
    expect(Directionality.of(t.element(find.text('الدروس').first)), TextDirection.rtl);
    if (shot) {
      await t.runAsync(() async {
        final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/ar_shots/spokenenglish.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
