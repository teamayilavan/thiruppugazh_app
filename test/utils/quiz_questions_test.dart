import 'dart:math';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/utils/quiz_questions.dart';

import '../support/learning_fixtures.dart';

/// 16 distinct lines in verses of two.
List<String> distinctLines([int n = 16]) => [
  for (var i = 0; i < n; i++) 'வரி எண் ${'அஆஇஈஉஊஎஏஐஒஓஔகஙசஞடணதந'[i]} பாடல்',
];

List<String> flat(List<QuizQuestion> qs) => [
  for (final q in qs) q.runtimeType.toString(),
];

void main() {
  group('isPlayable', () {
    test('a damaged song is never played', () {
      expect(isPlayable(learningSong(id: 179)), isFalse);
    });
    test('a song with fewer than 4 lines is not played', () {
      expect(isPlayable(learningSong(lyrics: distinctLines(3))), isFalse);
    });
    test('an ordinary song is played', () {
      expect(isPlayable(learningSong(lyrics: distinctLines())), isTrue);
    });
  });

  group('songRound', () {
    final song = learningSong(lyrics: distinctLines());

    test('at most 10 questions, in song order, no type over 4', () {
      final round = songRound(song, Random(1));
      expect(round.length, inInclusiveRange(1, 10));
      for (var i = 1; i < round.length; i++) {
        expect(
          round[i].verseIndex,
          greaterThanOrEqualTo(round[i - 1].verseIndex),
        );
      }
      final counts = <String, int>{};
      for (final t in flat(round)) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
      expect(counts.values.every((n) => n <= 4), isTrue, reason: '$counts');
    });

    test('next-line questions have 3 distinct choices and one right one', () {
      final lines = distinctLines();
      final round = songRound(song, Random(2));
      final next = round.whereType<NextLineQuestion>().toList();
      expect(next, isNotEmpty);
      for (final q in next) {
        expect(q.choices.length, quizChoiceCount);
        expect(q.choices.toSet().length, quizChoiceCount);
        expect(q.choices.where((c) => isCorrectChoice(c, q.answer)).length, 1);
        expect(lines[lines.indexOf(q.prompt) + 1], q.answer);
      }
    });

    test('a line followed by different lines is never a prompt', () {
      final lines = distinctLines();
      lines[0] = 'அ திரும்பும் வரி';
      lines[4] = 'அ திரும்பும் வரி';
      final refrain = learningSong(lyrics: lines);
      for (var seed = 0; seed < 20; seed++) {
        for (final q in songRound(
          refrain,
          Random(seed),
        ).whereType<NextLineQuestion>()) {
          expect(q.prompt, isNot('அ திரும்பும் வரி'));
        }
      }
    });

    test('order questions are 4 lines, shuffled, never already solved', () {
      for (var seed = 0; seed < 10; seed++) {
        for (final q in songRound(
          song,
          Random(seed),
        ).whereType<OrderQuestion>()) {
          expect(q.answer.length, 4);
          expect([...q.shuffled]..sort(), [...q.answer]..sort());
          expect(q.shuffled, isNot(q.answer));
        }
      }
    });

    test('a window with two equal lines makes no order question', () {
      final song4 = learningSong(
        lyrics: ['ஒன்று வரி', 'இரண்டு வரி', 'ஒன்று வரி', 'நான்கு வரி'],
      );
      for (var seed = 0; seed < 10; seed++) {
        expect(
          songRound(song4, Random(seed)).whereType<OrderQuestion>(),
          isEmpty,
        );
      }
    });

    test('a 4-line song asks a few questions', () {
      final round = songRound(
        learningSong(lyrics: distinctLines(4)),
        Random(1),
      );
      expect(round.length, inInclusiveRange(1, 4));
    });

    test('a song without a tune still plays', () {
      final round = songRound(
        learningSong(lyrics: distinctLines(), tuneLength: 0),
        Random(1),
      );
      expect(round, isNotEmpty);
    });

    test('the same seed gives the same round', () {
      String describe(List<QuizQuestion> qs) => qs
          .map(
            (q) => switch (q) {
              NextLineQuestion() => 'N${q.prompt}${q.choices}',
              OrderQuestion() => 'O${q.shuffled}',
              MissingWordQuestion() => 'M${q.fullLine}${q.choices}',
              MeaningQuestion() => 'E${q.phrase}${q.choices}',
            },
          )
          .join('|');
      expect(
        describe(songRound(song, Random(7))),
        describe(songRound(song, Random(7))),
      );
    });
  });

  group('missing word', () {
    const words = [
      'முருகா',
      'கந்தனே',
      'வேலவா',
      'குமரா',
      'சரவணா',
      'மயிலோனே',
      'அழகனே',
      'தலைவனே',
      'குகனே',
      'சேவலோனே',
      'பாலனே',
      'வள்ளிநாதா',
      'அரசனே',
      'செல்வனே',
      'இறைவனே',
      'பெருமானே',
      'தேவனே',
      'நாதனே',
    ];
    final lines = [
      for (var i = 0; i < 16; i++)
        '${words[i]} ${words[i + 1]} ${words[i + 2]}',
    ];

    test('blanks a real word of 3 or more letters from a trusted split', () {
      final song = learningSong(lyrics: lines, split: lines);
      final missing = [
        for (var seed = 0; seed < 10; seed++)
          ...songRound(song, Random(seed)).whereType<MissingWordQuestion>(),
      ];
      expect(missing, isNotEmpty);
      for (final q in missing) {
        expect(q.answer.characters.length, greaterThanOrEqualTo(3));
        expect(q.answer, isNot('–'));
        expect('${q.before}${q.answer}${q.after}', q.fullLine);
        expect(q.choices.length, quizChoiceCount);
        expect(q.choices.toSet().length, quizChoiceCount);
        expect(q.choices.where((c) => isCorrectChoice(c, q.answer)).length, 1);
      }
    });

    String key(String w) =>
        String.fromCharCodes(w.runes.where((r) => r >= 0x0B80 && r <= 0x0BFF));

    test('punctuation never makes two choices of one word', () {
      // The same words, some with a comma, a full stop or a bracketed letter.
      final marked = [
        for (var i = 0; i < 16; i++)
          i.isEven
              ? '${words[i]}, ${words[i + 1]}. (${words[i + 2]})'
              : '${words[i]} ${words[i + 1]} ${words[i + 2]}',
      ];
      final song = learningSong(lyrics: marked, split: marked);
      var asked = 0;
      for (var seed = 0; seed < 30; seed++) {
        for (final q in songRound(
          song,
          Random(seed),
        ).whereType<MissingWordQuestion>()) {
          asked++;
          expect(
            q.choices.map(key).toSet().length,
            quizChoiceCount,
            reason: '${q.choices}',
          );
          expect(q.answer, key(q.answer), reason: 'blank only the word');
          expect('${q.before}${q.answer}${q.after}', q.fullLine);
        }
      }
      expect(asked, greaterThan(0));
    });

    test('no wrong word turns the line into another line of the song', () {
      final twin = [...lines];
      // Line 3 differs from line 1 by its middle word only.
      final parts = lines[1].split(' ');
      twin[3] = '${parts[0]} ${words[9]} ${parts[2]}';
      final song = learningSong(lyrics: twin, split: twin);
      for (var seed = 0; seed < 400; seed++) {
        for (final q in songRound(
          song,
          Random(seed),
        ).whereType<MissingWordQuestion>()) {
          for (final c in q.choices) {
            if (isCorrectChoice(c, q.answer)) continue;
            final made = '${q.before}$c${q.after}';
            expect(twin.contains(made), isFalse, reason: made);
          }
        }
      }
    });

    test('no missing word when the split belongs to another song', () {
      final other = [
        for (var i = 0; i < 16; i++) 'கொக்கு பறக்குது ஓடையில் மீன் $i',
      ];
      final song = learningSong(lyrics: lines, split: other);
      for (var seed = 0; seed < 10; seed++) {
        expect(
          songRound(song, Random(seed)).whereType<MissingWordQuestion>(),
          isEmpty,
        );
      }
    });
  });

  group('meaning', () {
    Song withMeanings(List<String> words, List<String> meanings) {
      final base = learningSong(lyrics: distinctLines());
      return Song(
        id: base.id,
        title: base.title,
        kaumaramId: base.kaumaramId,
        lyrics: '',
        place: '',
        tune: '',
        lyricsList: base.lyricsList,
        tuneList: base.tuneList,
        words: words,
        meanings: meanings,
        pathavurai: '',
        patham: const [],
      );
    }

    final words = [for (var i = 0; i < 6; i++) 'சொல் $i'];
    final meanings = [for (var i = 0; i < 6; i++) '... பொருள் எண் $i*'];

    test('asks the meaning of a phrase with cleaned meanings', () {
      final song = withMeanings(words, meanings);
      final asked = [
        for (var seed = 0; seed < 10; seed++)
          ...songRound(song, Random(seed)).whereType<MeaningQuestion>(),
      ];
      expect(asked, isNotEmpty);
      final cleaned = meanings.map(cleanMeaning).toSet();
      for (final q in asked) {
        expect(words, contains(q.phrase));
        expect(q.answer, cleanMeaning(meanings[words.indexOf(q.phrase)]));
        expect(cleaned.containsAll(q.choices), isTrue);
        expect(q.choices.toSet().length, quizChoiceCount);
        expect(q.choices.where((c) => isCorrectChoice(c, q.answer)).length, 1);
      }
    });

    test('no meaning question when words and meanings do not pair up', () {
      for (final song in [
        withMeanings(words, meanings.sublist(1)),
        withMeanings(words.sublist(0, 3), meanings.sublist(0, 3)),
      ]) {
        for (var seed = 0; seed < 10; seed++) {
          expect(
            songRound(song, Random(seed)).whereType<MeaningQuestion>(),
            isEmpty,
          );
        }
      }
    });

    test('a meaning too long for a card is never asked or offered', () {
      final long = 'நீண்ட பொருள் ' * 20;
      final song = withMeanings(words, [long, ...meanings.sublist(1)]);
      for (var seed = 0; seed < 20; seed++) {
        for (final q in songRound(
          song,
          Random(seed),
        ).whereType<MeaningQuestion>()) {
          expect(
            q.choices.every((c) => c.length <= quizMaxMeaningLength),
            isTrue,
          );
          expect(q.phrase, isNot(words.first));
        }
      }
    });

    test('a phrase that appears twice never offers its other meaning', () {
      final twice = [...words]..[3] = words[0];
      final song = withMeanings(twice, meanings);
      for (var seed = 0; seed < 30; seed++) {
        for (final q in songRound(
          song,
          Random(seed),
        ).whereType<MeaningQuestion>()) {
          final own = {
            for (var i = 0; i < twice.length; i++)
              if (twice[i] == q.phrase) cleanMeaning(meanings[i]),
          };
          expect(
            q.choices.where(own.contains).length,
            1,
            reason: '${q.phrase}: ${q.choices}',
          );
        }
      }
    });

    test('cleanMeaning drops leading dots, stars and extra spaces', () {
      expect(cleanMeaning('... விழியை* காகம்  '), 'விழியை காகம்');
    });
  });

  group('a quiz of one song', () {
    final song = learningSong(lyrics: distinctLines());

    test('is a full round, not one question', () {
      expect(mixedRound([song], Random(3), verses: {}).length, greaterThan(5));
    });

    test('asks only about the verses learned', () {
      for (var seed = 0; seed < 20; seed++) {
        final round = mixedRound(
          [song],
          Random(seed),
          verses: {
            song.id: {0, 1},
          },
        );
        expect(round, isNotEmpty);
        final learned = distinctLines().take(4).toList();
        for (final q in round) {
          expect(q.verseIndex, lessThan(2));
          if (q is NextLineQuestion) expect(learned, contains(q.answer));
          if (q is OrderQuestion) {
            expect(learned, containsAll(q.answer));
          }
        }
      }
    });
  });
}
