import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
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
}
