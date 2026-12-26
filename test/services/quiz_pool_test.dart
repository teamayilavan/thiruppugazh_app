import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/services/quiz_pool.dart';
import 'package:thiruppugazh/utils/quiz_questions.dart';

import '../support/learning_fixtures.dart';

List<String> _lines(int id) => [
  for (var i = 0; i < 8; i++) 'பாடல் $id வரி ${'அஆஇஈஉஊஎஏ'[i]}',
];

Song _song(int id) => learningSong(id: id, lyrics: _lines(id));

/// Holds every id asked for, and the given favorites.
class _Repo extends SongRepository {
  _Repo({this.favorites = const []});
  final List<Song> favorites;
  final List<List<int>> asked = [];

  @override
  Future<List<Song>> getFavoriteSongs() async => favorites;

  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async {
    asked.add(ids);
    return [for (final id in ids) _song(id)];
  }
}

void main() {
  test('a fresh install plays from the starter list', () async {
    final pool = await quickRoundPool(
      repository: _Repo(),
      learning: const [],
      recentIds: const [],
    );
    expect(pool.length, greaterThanOrEqualTo(quickRoundMinSongs));
    expect(pool.every((s) => quizStarterSongIds.contains(s.id)), isTrue);
  });

  test('enough own songs need no starter songs', () async {
    final pool = await quickRoundPool(
      repository: _Repo(
        favorites: [
          for (final id in [20, 21, 22]) _song(id),
        ],
      ),
      learning: [_song(23), _song(20)],
      recentIds: const [24, 25],
    );
    expect(pool.map((s) => s.id).toList()..sort(), [20, 21, 22, 23, 24, 25]);
  });

  test('a damaged favorite is left out and the pool is topped up', () async {
    final pool = await quickRoundPool(
      repository: _Repo(favorites: [_song(179), _song(20)]),
      learning: const [],
      recentIds: const [],
    );
    final ids = pool.map((s) => s.id).toList();
    expect(ids, isNot(contains(179)));
    expect(ids.first, 20);
    expect(ids.length, quickRoundMinSongs);
  });

  test('in English, only songs that can be asked in English', () async {
    Song both(int id) => learningSong(
      id: id,
      lyrics: _lines(id),
      english: [for (var i = 0; i < 8; i++) 'song $id line ${'abcdefgh'[i]}'],
    );
    final pool = await quickRoundPool(
      repository: _Repo(favorites: [_song(20), both(21)]),
      learning: [both(22)],
      recentIds: const [],
      english: true,
    );
    expect(pool.map((s) => s.id), [21, 22]);
    final round = mixedRound(pool, Random(1), english: true);
    expect(round, isNotEmpty);
    for (final q in round.whereType<OrderQuestion>()) {
      expect(q.answer.first, startsWith('song ${q.songId}'));
    }
    // The same songs in Tamil, as before.
    for (final q in mixedRound(pool, Random(1)).whereType<OrderQuestion>()) {
      expect(q.answer.first, startsWith('பாடல்'));
    }
  });

  group('mixedRound', () {
    final songs = [
      for (final id in [31, 32, 33, 34, 35]) _song(id),
    ];

    test('10 questions, at most 3 a song, never two in a row', () {
      for (var seed = 0; seed < 10; seed++) {
        final round = mixedRound(songs, Random(seed));
        expect(round.length, 10);
        final counts = <int, int>{};
        for (final q in round) {
          counts[q.songId] = (counts[q.songId] ?? 0) + 1;
        }
        expect(counts.values.every((n) => n <= 3), isTrue);
        for (var i = 1; i < round.length; i++) {
          expect(round[i].songId, isNot(round[i - 1].songId));
        }
      }
    });

    test('question types are mixed, never one type more than 4', () {
      // Songs that can make every type: words, meanings and a trusted split.
      Song rich(int id) {
        final words = [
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
        ];
        final lines = [
          for (var i = 0; i < 8; i++)
            '${words[i]} ${words[i + 1]} ${words[i + 2]} $id',
        ];
        final base = learningSong(id: id, lyrics: lines, split: lines);
        return Song(
          id: id,
          title: base.title,
          kaumaramId: base.kaumaramId,
          lyrics: '',
          place: '',
          tune: '',
          lyricsList: lines,
          tuneList: base.tuneList,
          words: [for (var i = 0; i < 6; i++) 'சொல் $id $i'],
          meanings: [for (var i = 0; i < 6; i++) 'பொருள் $id $i'],
          pathavurai: '',
          patham: const [],
          mayuragiriLyricsSeparatedList: lines,
        );
      }

      final pool = [
        for (final id in [41, 42, 43, 44, 45]) rich(id),
      ];
      for (var seed = 0; seed < 30; seed++) {
        final counts = <Type, int>{};
        for (final q in mixedRound(pool, Random(seed))) {
          counts[q.runtimeType] = (counts[q.runtimeType] ?? 0) + 1;
        }
        expect(counts.values.every((n) => n <= 4), isTrue, reason: '$counts');
        expect(counts.length, greaterThanOrEqualTo(3), reason: '$counts');
      }
    });

    test('a very large pool is cut down before questions are made', () {
      final many = [for (var id = 100; id < 400; id++) _song(id)];
      final round = mixedRound(many, Random(3));
      expect(round.length, 10);
      expect(quickRoundMaxSongs, lessThanOrEqualTo(20));
      expect(
        round.map((q) => q.songId).toSet().length,
        lessThanOrEqualTo(quickRoundMaxSongs),
      );
    });

    test('one song gives at most 3, none gives nothing', () {
      expect(
        mixedRound([songs.first], Random(1)).length,
        inInclusiveRange(1, 3),
      );
      expect(mixedRound(const [], Random(1)), isEmpty);
    });
  });
}
