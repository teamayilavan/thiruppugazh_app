import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/services/learning_planner.dart';
import 'package:thiruppugazh/services/learning_scheduler.dart';

import '../support/fake_learning_store.dart';
import '../support/fake_song_repo.dart';
import '../support/learning_fixtures.dart';

class _BrokenStore extends FakeLearningStore {
  bool broken = true;

  @override
  Future<List<LearningSong>> songs() async =>
      broken ? throw StateError('unreadable') : super.songs();
}

class _Repo extends FakeSongRepo {
  List<String> lines = [for (var i = 0; i < 16; i++) 'வரி ${'க' * (i + 1)}'];

  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids) learningSong(id: id, lyrics: lines),
  ];

  void changed() => notifyListeners();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Repo repo;
  late FakeLearningStore store;
  var now = DateTime(2027, 1, 10, 7);

  Future<LearningProvider> make() async {
    final provider = LearningProvider(
      store: store,
      songs: repo,
      clock: () => now,
    );
    await provider.ready;
    return provider;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _Repo();
    store = FakeLearningStore();
    now = DateTime(2027, 1, 10, 7);
  });

  test(
    'adding a song offers its first verses; they come due next day',
    () async {
      final p = await make();
      await p.setRange(1, 0, null);
      expect(p.plan().newOffered, 2);
      await p.saveNewVerse(1, 0);
      await p.saveNewVerse(1, 1);
      expect(p.plan().cards, isEmpty);
      expect((p.entryFor(1)!.started, p.entryFor(1)!.chosen), (2, 8));

      now = DateTime(2027, 1, 11, 7);
      await p.reload();
      expect(p.plan().dueTotal, 2);
      await p.saveRating(1, 0, Rating.good);
      expect(store.rows[(1, 0)]!.box, 2);
    },
  );

  test(
    'corrected lyrics are flagged and an inserted verse moves rows',
    () async {
      final p = await make();
      await p.setRange(1, 0, null);
      await p.saveNewVerse(1, 0);
      repo.lines = ['புதிய', 'அடி', ...repo.lines];
      repo.changed();
      await p.reload();
      expect(store.rows.keys, [(1, 1)]);

      repo.lines = [...repo.lines]..[2] = 'மாற்றம்';
      await p.reload();
      expect(p.plan().cards.first.kind, CardKind.corrected);
    },
  );

  test('a verse answered in two open sessions is scored once', () async {
    final p = await make();
    await p.setRange(1, 0, null);
    await p.saveNewVerse(1, 0);
    now = DateTime(2027, 1, 11, 7);
    await p.saveRating(1, 0, Rating.good);
    await p.saveRating(1, 0, Rating.good);
    expect((store.rows[(1, 0)]!.box, store.rows[(1, 0)]!.reviews), (2, 1));
    await p.saveNewVerse(1, 0);
    expect(store.rows[(1, 0)]!.box, 2);
  });

  test('pause hides a song, remove forgets it', () async {
    final p = await make();
    await p.setRange(1, 0, null);
    await p.setPaused(1, true);
    expect(p.plan().cards, isEmpty);
    await p.removeSong(1);
    expect(p.entries, isEmpty);
  });

  test('settings are kept and bad values fall back', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.learnNewVersesPerDayPrefsKey: 'many',
    });
    final p = await make();
    expect((p.newVersesPerDay, p.showTune), (2, true));
    await p.setNewVersesPerDay(9);
    expect(p.newVersesPerDay, 4);
    expect((await make()).newVersesPerDay, 4);
  });

  test('a new day brings new verses without a reload', () async {
    now = DateTime(2027, 1, 10, 23, 50);
    final p = await make();
    await p.setRange(1, 0, null);
    await p.saveNewVerse(1, 0);
    await p.saveNewVerse(1, 1);
    expect(p.plan().newOffered, 0);
    // Just past midnight is still the same evening.
    now = DateTime(2027, 1, 11, 0, 5);
    expect(p.plan().newOffered, 0);
    // A new day with the app left open: nothing has been reloaded.
    now = DateTime(2027, 1, 11, 3, 5);
    expect(p.plan().newOffered, 2);
  });

  test('a list that cannot be read is reported, then read on retry', () async {
    store = _BrokenStore();
    final p = await make();
    expect(p.loadFailed, isTrue);
    (store as _BrokenStore).broken = false;
    await p.reload();
    expect(p.loadFailed, isFalse);
  });

  group("learning a prayer's verses", () {
    test('adds the song with just those verses', () async {
      final p = await make();
      await p.addVerses(1, 1, 2);
      expect(p.entryFor(1)!.learning.firstVerse, 1);
      expect(p.entryFor(1)!.learning.lastVerse, 2);
      expect(p.covers(1, 1, 2), isTrue);
      expect(p.covers(1, 0, 2), isFalse);
      expect(p.covers(2, 1, 2), isFalse);
    });

    test('widens a range already being learned and never narrows it', () async {
      final p = await make();
      await p.setRange(1, 1, 1);
      await p.addVerses(1, 3, 3);
      await p.addVerses(1, 2, 2);
      expect(p.entryFor(1)!.learning.firstVerse, 1);
      expect(p.entryFor(1)!.learning.lastVerse, 3);
    });

    test('keeps "to the end" when widening', () async {
      final p = await make();
      await p.setRange(1, 2, null);
      await p.addVerses(1, 0, 0);
      expect(p.entryFor(1)!.learning.firstVerse, 0);
      expect(p.entryFor(1)!.learning.lastVerse, isNull);
    });

    test('resumes a paused song', () async {
      final p = await make();
      await p.setRange(1, 0, 0);
      await p.setPaused(1, true);
      expect(p.covers(1, 0, 0), isFalse);
      await p.addVerses(1, 0, 0);
      expect(p.entryFor(1)!.learning.paused, isFalse);
    });
  });
  group('learned songs', () {
    Future<void> learnWholeSong(LearningProvider p, int box) async {
      await p.setRange(1, 0, null);
      for (var v = 0; v < 8; v++) {
        store.rows[(1, v)] = VerseProgress(
          songId: 1,
          verseIndex: v,
          verseHash: p.entryFor(1)!.state.verseHashes[v],
          box: box,
          dueOn: '2027-02-01',
          introducedAt: DateTime(2027, 1, 1),
          lastReviewedAt: DateTime(2027, 1, 8, 7),
          reviews: 3,
        );
      }
      await p.reload();
    }

    Future<void> recite(LearningProvider p) async {
      now = DateTime(2027, 1, 12, 7);
      await p.saveRecitation(1, Rating.good);
    }

    test(
      'a song held by heart is marked once, dated by its recitation',
      () async {
        final p = await make();
        await learnWholeSong(p, 4);
        // Every verse known, but never recited as a whole.
        expect(p.learnedSongIds, isEmpty);
        await recite(p);
        expect(p.learnedSongIds, {1});
        expect(store.learned.values.single.reachedOn, '2027-01-12');
        await p.reload();
        expect(store.learned, hasLength(1));
      },
    );

    test('stumbled verses go back to being practised one by one', () async {
      final p = await make();
      await learnWholeSong(p, 5);
      await p.saveRecitation(1, Rating.good, stumbled: {2, 5});
      expect(
        [for (var v = 0; v < 8; v++) store.rows[(1, v)]!.box],
        [5, 5, 3, 5, 5, 3, 5, 5],
      );
      expect(store.recited[1]!.passedOn, isNotNull);
      expect(p.entryFor(1)!.isByHeart, isFalse);
    });

    test('a recitation given twice in a day counts once', () async {
      final p = await make();
      await learnWholeSong(p, 5);
      await p.saveRecitation(1, Rating.good, stumbled: {2});
      final row = store.rows[(1, 2)]!.toMap();
      final recited = store.recited[1]!.toMap();
      await p.saveRecitation(1, Rating.good, stumbled: {2});
      expect(store.rows[(1, 2)]!.toMap(), row);
      expect(store.recited[1]!.toMap(), recited);
    });

    test('a slipped verse or a removed song keeps its mark', () async {
      final p = await make();
      await learnWholeSong(p, 4);
      await recite(p);
      store.rows[(1, 0)] = store.rows[(1, 0)]!.copyWith(box: 2);
      await p.reload();
      expect(p.entryFor(1)!.isByHeart, isFalse);
      expect(p.learnedSongIds, {1});
      await p.removeSong(1);
      expect(p.entryFor(1), isNull);
      expect(p.learnedSongIds, {1});
    });

    test('a song not yet by heart is not marked', () async {
      final p = await make();
      await learnWholeSong(p, 3);
      expect(p.learnedSongIds, isEmpty);
      expect(store.learned, isEmpty);
    });
  });

  group('practice', () {
    test('a song is practised at once, past the daily limit', () async {
      final p = await make();
      await p.setRange(1, 0, null);
      for (var v = 0; v < 8; v++) {
        await p.savePracticeNewVerse(1, v);
      }
      expect(p.entryFor(1)!.started, 8);
      // Ten times over changes nothing.
      for (var i = 0; i < 10; i++) {
        await p.savePractice(1, 0, Rating.good);
      }
      final row = store.rows[(1, 0)]!;
      expect((row.box, row.dueOn, row.reviews), (1, '2027-01-11', 0));
    });

    test('a due verse counts once, then is out of the daily review', () async {
      final p = await make();
      await p.setRange(1, 0, null);
      await p.saveNewVerse(1, 0);
      now = DateTime(2027, 1, 11, 7);
      await p.reload();
      await p.savePractice(1, 0, Rating.good);
      await p.savePractice(1, 0, Rating.good);
      expect((store.rows[(1, 0)]!.box, store.rows[(1, 0)]!.reviews), (2, 1));
      expect(p.plan().dueTotal, 0);
    });

    test('a new verse outside the range widens it, and stays paused', () async {
      final p = await make();
      await p.setRange(1, 0, 1);
      await p.setPaused(1, true);
      await p.savePracticeNewVerse(1, 3);
      final song = store.learning[1]!;
      expect((song.firstVerse, song.lastVerse, song.paused), (0, 3, true));
    });

    test(
      'a recitation in practice does not make a song by heart early',
      () async {
        final p = await make();
        await p.setRange(1, 0, null);
        for (var v = 0; v < 8; v++) {
          await p.savePracticeNewVerse(1, v);
        }
        await p.savePracticeRecitation(1, 0, 7, Rating.good);
        expect(store.recited, isEmpty);
        await p.savePracticeRecitation(1, 0, 7, Rating.again, stumbled: {2});
        expect((store.rows[(1, 2)]!.box, store.rows[(1, 2)]!.lapses), (1, 0));
      },
    );

    test('a recitation the schedule asks for counts in practice', () async {
      final p = await make();
      await p.setRange(1, 0, null);
      for (var v = 0; v < 8; v++) {
        await store.saveVerse(
          introduceVerse(
            songId: 1,
            verseIndex: v,
            hash: p.entryFor(1)!.state.verseHashes[v],
            now: now,
          ).copyWith(box: 3),
        );
      }
      await p.reload();
      await p.savePracticeRecitation(1, 0, 7, Rating.good);
      expect(store.recited[1]!.passedOn, '2027-01-10');
    });

    test('new verses can be left out of the daily review', () async {
      var p = await make();
      await p.setRange(1, 0, null);
      await p.setDailyNewOff(true);
      expect(p.plan().cards, isEmpty);
      p = await make();
      expect((p.dailyNewOff, p.newVersesPerDay), (true, 2));
    });
  });
}
