import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/utils/verse_hints.dart';

void main() {
  test('keeps the first letter of each word', () {
    expect(firstLettersHint('கைத்தல நிறைகனி'), 'கை… நி…');
    expect(firstLettersHint('Kaiththala niRaikani'), 'K… n…');
  });

  test('never splits a consonant from its mark', () {
    expect(firstLettersHint('க்ருபை ஸ்ரீ'), 'க்… ஸ்…');
  });

  test('keeps gap marks and tidies spaces', () {
    expect(firstLettersHint('  மெனவினை  ......  கடி  '), 'மெ… ...... க…');
    expect(firstLettersHint('   '), '');
  });
}
