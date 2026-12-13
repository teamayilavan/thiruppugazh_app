import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/utils/learning_verses.dart';

import '../support/learning_fixtures.dart';

void main() {
  test('a 16-line song with a 2-line tune has 8 verses of 2 lines', () {
    final verses = learningVerses(learningSong());
    expect(verses, hasLength(8));
    expect(verses.every((v) => v.length == 2), isTrue);
  });

  test('a song with no tune pairs its lines', () {
    expect(learningVerses(learningSong(tuneLength: 0)), hasLength(8));
  });

  test('damaged and empty songs cannot be learned', () {
    expect(isLearnable(learningSong()), isTrue);
    for (final id in [179, 834, 985, 1305]) {
      expect(isLearnable(learningSong(id: id)), isFalse, reason: '$id');
    }
    expect(isLearnable(learningSong(lyrics: const [])), isFalse);
  });

  test('English verses are offered only when they match line for line', () {
    final match = [for (var i = 0; i < 16; i++) 'line $i'];
    expect(matchingEnglishVerses(learningSong(english: match)), hasLength(8));
    expect(matchingEnglishVerses(learningSong()), isNull);
    expect(
      matchingEnglishVerses(
        learningSong(english: [...match, 'thanathana', 'thanathana']),
      ),
      isNull,
    );
    expect(
      matchingEnglishVerses(learningSong(english: match.sublist(0, 15))),
      isNull,
    );
  });
}
