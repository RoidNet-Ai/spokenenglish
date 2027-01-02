import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Both launch languages carry exactly the same keys, and neither table uses
/// Arabic-Indic digits: the order asks for 0-9 in every language.
void main() {
  final src = File('lib/core/l10n/strings.dart').readAsStringSync();

  Set<String> keysOf(String loc) {
    final start = src.indexOf("    '$loc': {");
    expect(start, greaterThan(0), reason: 'no table for $loc');
    final end = src.indexOf('\n    },', start);
    final block = src.substring(start, end > 0 ? end : src.length);
    return RegExp(r"^      '([^']+)':", multiLine: true)
        .allMatches(block)
        .map((m) => m.group(1)!)
        .toSet();
  }

  test('English and Arabic carry the same keys', () {
    final en = keysOf('en');
    final ar = keysOf('ar');
    expect(en.length, greaterThan(80));
    expect(en.difference(ar), isEmpty, reason: 'missing in Arabic');
    expect(ar.difference(en), isEmpty, reason: 'missing in English');
  });

  test('no Arabic-Indic digits in either table', () {
    expect(RegExp(r'[\u0660-\u0669\u06F0-\u06F9]').hasMatch(src), isFalse);
  });

  test('every key used in lib exists in the table', () {
    final en = keysOf('en');
    final used = <String>{};
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"\.tr\('([^']+)'")
          .allMatches(f.readAsStringSync())) {
        used.add(m.group(1)!);
      }
    }
    expect(used.difference(en), isEmpty, reason: 'keys with no translation');
  });
}
