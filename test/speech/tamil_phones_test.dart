import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/speech/spoken_line.dart';
import 'package:thiruppugazh/speech/tamil_phones.dart';

void main() {
  // Built by scripts/kuyil/build_phone_fixture.py. Point KUYIL_FIXTURE at a
  // file made with EVERY = 1 to check every line in the database.
  test('lyric lines give the same sounds as the original frontend', () {
    final path =
        Platform.environment['KUYIL_FIXTURE'] ??
        'test/speech/kuyil_phones.json';
    final expected =
        (jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>)
            .cast<String, String>();
    expect(expected, isNotEmpty);
    final wrong = <String>[];
    expected.forEach((line, phones) {
      final got = SpokenLine.parse(line).phones;
      final spoken = got.sublist(1, got.length - 1).join(' ');
      if (spoken != phones) wrong.add('$line\n  want $phones\n  got  $spoken');
    });
    expect(wrong.take(10).join('\n'), isEmpty, reason: '${wrong.length} wrong');
  });

  test('context rules', () {
    String say(String w) => tamilPhones(w).join(' ');
    expect(say('படம்'), 'p a D a m');
    expect(say('வெற்றி'), 'v e tr i');
    expect(say('ஒன்று'), 'o n dr ux');
    expect(say('பஞ்சு'), 'p a ny j ux');
    expect(say('ஸ்ரீ'), 's r i:');
    expect(say('ஃபோன்'), 'f o: n');
    expect(say('–'), '');
  });
}
