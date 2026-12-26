import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/utils/verse_fingerprint.dart';

void main() {
  const verse = ['கைத்தல நிறைகனி', 'அப்பமொ டவல்பொரி'];

  // Expected values come from an independent Python FNV-1a.
  test('pinned values never change between releases', () {
    expect(verseFingerprint(verse), 'f1:bf0ea6c7');
    expect(verseFingerprint(const []), 'f1:811c9dc5');
  });

  test('spacing, gap marks, punctuation and line breaks do not matter', () {
    expect(
      verseFingerprint(['கைத்தல  நிறைகனி ...... அப்பமொ,', 'டவல்பொரி!']),
      verseFingerprint(verse),
    );
  });

  test('a changed letter or swapped lines change it', () {
    expect(
      verseFingerprint(['கைத்தல நிறைகணி', verse[1]]),
      isNot(verseFingerprint(verse)),
    );
    expect(
      verseFingerprint(verse.reversed.toList()),
      isNot(verseFingerprint(verse)),
    );
  });
}
