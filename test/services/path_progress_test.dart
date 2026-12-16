import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/services/learning_planner.dart';
import 'package:thiruppugazh/services/path_progress.dart';

import '../support/learning_fixtures.dart';

void main() {
  LearningEntry entry(
    int id, {
    required List<int> boxes,
    int verses = 4,
    int first = 0,
    int? last,
  }) => LearningEntry(
    song: learningSong(id: id),
    state: LearningSongState(
      song: LearningSong(
        songId: id,
        addedAt: DateTime(2027, 1, 1),
        firstVerse: first,
        lastVerse: last,
      ),
      verseHashes: [for (var i = 0; i < verses; i++) 'h$i'],
      progress: [
        for (var i = 0; i < boxes.length; i++)
          VerseProgress(
            songId: id,
            verseIndex: first + i,
            verseHash: 'h${first + i}',
            box: boxes[i],
            dueOn: '2027-01-02',
            introducedAt: DateTime(2027, 1, 1),
          ),
      ],
    ),
  );

  test('a song is by heart only when every verse of the whole song is', () {
    expect(isByHeart(entry(1, boxes: [4, 5, 6, 4])), isTrue);
    expect(isByHeart(entry(1, boxes: [4, 5, 6, 3])), isFalse);
    // A verse never started blocks it.
    expect(isByHeart(entry(1, boxes: [4, 5, 6])), isFalse);
    // Half a song is not the song.
    expect(isByHeart(entry(1, boxes: [4, 4], first: 0, last: 1)), isFalse);
  });

  test('status: not begun, learning, by heart', () {
    expect(songStatus(null), PathSongStatus.notBegun);
    expect(songStatus(entry(1, boxes: [1])), PathSongStatus.learning);
    expect(songStatus(entry(1, boxes: [4, 4, 4, 4])), PathSongStatus.byHeart);
  });

  test('levels are counted from the learning list', () {
    final entries = {
      1: entry(1, boxes: [4, 4, 4, 4]),
      2: entry(2, boxes: [2]),
      3: entry(3, boxes: [5, 5, 5, 5]),
    };
    final p = levelProgress([1, 2, 3, 4], (id) => entries[id]);
    expect(p.total, 4);
    expect(p.byHeart, 2);
    expect(p.learning, 1);
    expect(p.begun, 3);
    expect(p.complete, isFalse);
    expect(levelProgress([1, 3], (id) => entries[id]).complete, isTrue);
    expect(levelProgress([], (id) => null).complete, isFalse);
  });

  test('the whole path adds its levels together', () {
    final entries = {
      1: entry(1, boxes: [4, 4, 4, 4]),
    };
    final p = pathProgress([
      [1, 2],
      [3],
    ], (id) => entries[id]);
    expect(p.total, 3);
    expect(p.byHeart, 1);
  });
}
