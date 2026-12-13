import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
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

  test('a word-split is shown only when it is of the same text', () {
    final lyrics = [for (var i = 0; i < 4; i++) 'கைத்தல நிறைகனி அப்பமொ'];
    final split = [for (var i = 0; i < 4; i++) 'கைத் தல நிறை கனி அப்பமொ'];
    final other = [for (var i = 0; i < 4; i++) 'முத்தைத் தரு பத்தித் திரு'];
    Song song(List<String> s) => learningSong(lyrics: lyrics, split: s);
    expect(trustedWordSplit(song(split)), hasLength(2));
    expect(trustedWordSplit(song(other)), isNull);
    expect(trustedWordSplit(song(split.sublist(0, 2))), isNull);
    expect(trustedWordSplit(song(const [])), isNull);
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
