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
      final natural = List.filled(line.phones.length, 10);
      expect(
        line.stretch(a, SpeechVoice.female, natural)[vowel],
        lessThan(line.stretch(b, SpeechVoice.female, natural)[vowel]),
      );
    }
    final slow = line.stretch(
      SpeechPace.slow,
      SpeechVoice.female,
      List.filled(line.phones.length, 10),
    );
    expect(slow[0], 1);
    expect(slow[gap], 0, reason: 'the gap is its floor, always the same');
    expect(line.tokens.first, 1);
    expect(line.tokens.last, 2);
  });

  test('a hurried word and a dragged one come out nearly alike', () {
    final line = SpokenLine.parse('வடி வடி');
    final gap = line.phones.indexOf('<space>');
    // The second is said half as slowly again.
    final natural = [
      for (var i = 0; i < line.phones.length; i++) i < gap ? 6 : 9,
    ];
    final stretch = line.stretch(
      SpeechPace.steady,
      SpeechVoice.female,
      natural,
    );
    double length(int from, int to) {
      var sum = 0.0;
      for (var i = from; i < to; i++) {
        sum += natural[i] * stretch[i];
      }
      return sum;
    }

    final first = length(1, gap);
    final second = length(gap + 1, line.phones.length - 1);
    expect(second / first, inInclusiveRange(1, 1.15));
  });

  group('in English letters', () {
    test('each word is marked where it is said', () {
      final line = SpokenLine.parse('வண் சிவ ஞான', english: 'vaN siva njAna');
      final tamil = SpokenLine.parse('வண் சிவ ஞான');
      final frames = List.filled(tamil.phones.length, 10);
      expect(line.words, ['vaN', 'siva', 'njAna']);
      expect(line.phones, tamil.phones);
      expect(line.wordStarts(frames), tamil.wordStarts(frames));
    });

    test('words cut in other places still follow the voice', () {
      final line = SpokenLine.parse(
        'மிக வானில் இந்து – வெயில் காய',
        english: 'migavAnil indhu ...... veyilkAya',
      );
      final starts = line.wordStarts(List.filled(line.phones.length, 10));
      expect(starts[2], isNull);
      expect(starts[0]! < starts[1]! && starts[1]! < starts[3]!, isTrue);
      // The last word opens at வெ, after the pause.
      expect(starts[3], (line.phones.indexOf(',') + 1) * 100);
    });
  });
}
