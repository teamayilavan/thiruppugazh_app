import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/speech/spoken_line.dart';

void main() {
  test('a dash is a pause and is not a spoken word', () {
    final line = SpokenLine.parse('வெந்தது கோடி – இனிமேலோ');
    expect(line.words, ['வெந்தது', 'கோடி', '–', 'இனிமேலோ']);
    expect(line.phones.where((p) => p == ',').length, 1);
    final starts = line.wordStarts(List.filled(line.phones.length, 10));
    expect(starts[2], isNull);
    // <bos> is first, so the first word starts after it.
    expect(starts[0], 100);
    expect(starts[3], line.phones.indexOf(',') * 100 + 100);
  });

  test('bracketed letters are read as part of the word', () {
    expect(
      SpokenLine.parse('சந்த(ம்)').phones,
      SpokenLine.parse('சந்தம்').phones,
    );
  });

  test('a line with nothing to say is not spoken', () {
    expect(SpokenLine.parse('').isSpoken, isFalse);
    expect(SpokenLine.parse('...... –').isSpoken, isFalse);
  });

  test('every line of the word-splits added later can be read', () {
    final sources =
        jsonDecode(File('scripts/word_splits.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final songs in sources.values) {
      for (final song in (songs as Map<String, dynamic>).entries) {
        for (final line in (song.value as List).cast<String>()) {
          final spoken = SpokenLine.parse(line);
          expect(spoken.isSpoken, isTrue, reason: '${song.key}: $line');
          expect(spoken.tokens.length, spoken.phones.length);
        }
      }
    }
  });

  test('slower paces stretch more and keep words further apart', () {
    final line = SpokenLine.parse('வண் சிவ');
    final gap = line.phones.indexOf('<space>');
    final vowel = line.phones.indexOf('a');
    for (final (a, b) in [
      (SpeechPace.fast, SpeechPace.steady),
      (SpeechPace.steady, SpeechPace.slow),
    ]) {
      expect(line.floor(a)[gap], lessThan(line.floor(b)[gap]));
      expect(line.stretch(a)[vowel], lessThan(line.stretch(b)[vowel]));
    }
    expect(line.stretch(SpeechPace.slow)[0], 1);
    expect(line.tokens.first, 1);
    expect(line.tokens.last, 2);
  });
}
