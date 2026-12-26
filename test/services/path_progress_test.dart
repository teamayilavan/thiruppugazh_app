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
    DateTime? added,
    bool paused = false,
    bool recited = true,
  }) => LearningEntry(
    song: learningSong(id: id),
    state: LearningSongState(
      song: LearningSong(
        songId: id,
        addedAt: added ?? DateTime(2027, 1, 1),
        firstVerse: first,
        lastVerse: last,
        paused: paused,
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
      recitation: recited
          ? SongRecitation(
              songId: id,
              box: 4,
              dueOn: '2027-02-01',
              passedOn: '2027-01-02',
            )
          : null,
    ),
  );

  test('a song is by heart only when every verse of the whole song is', () {
    expect(entry(1, boxes: [4, 5, 6, 4]).isByHeart, isTrue);
    expect(entry(1, boxes: [4, 5, 6, 3]).isByHeart, isFalse);
    // A verse never started blocks it.
    expect(entry(1, boxes: [4, 5, 6]).isByHeart, isFalse);
    // Half a song is not the song.
    expect(entry(1, boxes: [4, 4], first: 0, last: 1).isByHeart, isFalse);
  });

  test('verses alone do not make a song by heart without a recitation', () {
    expect(entry(1, boxes: [6, 6, 6, 6], recited: false).isByHeart, isFalse);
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

  group('nextStep', () {
    final levels = [
      [1, 2],
      [3, 4],
      [5],
    ];

    test('starts at the first song when nothing is begun', () {
      expect(nextStep(levels, (id) => null, {}), (level: 1, songId: 1));
    });

    test('skips songs on the list and songs learned', () {
      final entries = {
        1: entry(1, boxes: [1]),
      };
      expect(nextStep(levels, (id) => entries[id], {}), (level: 1, songId: 2));
      expect(nextStep(levels, (id) => null, {1, 2}), (level: 2, songId: 3));
    });

    test('continues in the level of the latest song added', () {
      final entries = {
        1: entry(1, boxes: [4, 4, 4, 4]),
        3: entry(3, boxes: [1], added: DateTime(2027, 2, 1)),
      };
      // Song 3 (level 2) is the latest unfinished: continue there.
      expect(nextStep(levels, (id) => entries[id], {1}), (level: 2, songId: 4));
    });

    test('goes back for what was skipped, and ends when all are begun', () {
      final entries = {
        4: entry(4, boxes: [1]),
        3: entry(3, boxes: [1], added: DateTime(2027, 2, 1)),
        5: entry(5, boxes: [1]),
      };
      expect(nextStep(levels, (id) => entries[id], {}), (level: 1, songId: 1));
      expect(nextStep(levels, (id) => entries[id], {1, 2}), isNull);
    });

    test('a paused song is never offered', () {
      final entries = {
        1: entry(1, boxes: [1], paused: true),
      };
      expect(nextStep(levels, (id) => entries[id], {}), (level: 1, songId: 2));
    });
  });

  test('the path carries on with a song that has verses to start', () {
    const levels = [
      [1, 2],
      [3],
    ];
    ({int level, int songId})? at(Map<int, LearningEntry> entries) =>
        continueStep(levels, (id) => entries[id], {});
    expect(at({3: entry(3, boxes: [1])}), (level: 2, songId: 3));
    // All its verses are started: on to the next one not begun.
    expect(at({1: entry(1, boxes: [1, 1, 1, 1])}), (level: 1, songId: 2));
    expect(at({1: entry(1, boxes: [1], paused: true)}), (level: 1, songId: 2));
  });

  test('a level is reported when its last song becomes by heart', () {
    const levels = [
      [1, 2],
      [3],
      [4],
    ];
    expect(levelsCompletedBetween(levels, {1, 4}, {1, 2, 3, 4}), [1, 2]);
    expect(levelsCompletedBetween(levels, {4}, {4, 1}), isEmpty);
  });
}
