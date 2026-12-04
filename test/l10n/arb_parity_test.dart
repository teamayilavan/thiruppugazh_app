import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _messageKeys(String path) {
  final map = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return map.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('app_en.arb and app_ta.arb define the same messages', () {
    final en = _messageKeys('lib/l10n/app_en.arb');
    final ta = _messageKeys('lib/l10n/app_ta.arb');

    expect(en.difference(ta), isEmpty, reason: 'missing from app_ta.arb');
    expect(ta.difference(en), isEmpty, reason: 'missing from app_en.arb');
  });

  test('no ARB file repeats a key (only the last copy would count)', () {
    final keyLine = RegExp(r'^  "([^"]+)":', multiLine: true);
    for (final path in ['lib/l10n/app_en.arb', 'lib/l10n/app_ta.arb']) {
      final keys = keyLine
          .allMatches(File(path).readAsStringSync())
          .map((m) => m.group(1)!)
          .toList();
      final repeated = keys.where(
        (k) => keys.indexOf(k) != keys.lastIndexOf(k),
      );
      expect(repeated.toSet(), isEmpty, reason: path);
    }
  });

  test('Discover texts name the More page, not the old Settings page', () {
    final en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final ta =
        jsonDecode(File('lib/l10n/app_ta.arb').readAsStringSync())
            as Map<String, dynamic>;
    for (final key in en.keys.where((k) => k.startsWith('discover'))) {
      expect(en[key], isNot(contains('Settings')), reason: key);
      expect(ta[key], isNot(contains('அமைப்புகளி')), reason: key);
    }
  });
}
