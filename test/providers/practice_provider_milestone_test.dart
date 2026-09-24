import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/constants/arupadai.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/providers/practice_provider.dart';
import 'package:thiruppugazh/services/milestone_service.dart';

/// Covers the T6 hook-in: `PracticeProvider.recordCompletion` detecting and
/// queuing milestones. `milestone_service_test.dart` covers the pure
/// detection logic and `milestone_persistence_test.dart` covers the raw DB
/// insert-once guarantee; this file covers the two wired together through
/// the provider's actual completion flow.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync(
      'thiruppugazh_provider_milestone_test_',
    );
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    DatabaseHelper().resetDatabaseForTesting();
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {
      // Best-effort cleanup.
    }
  });

  /// Drains and discards every currently-queued milestone, returning their
  /// keys. Used to clear an intermediate corpus threshold (e.g. `songs_6`)
  /// that single-song-at-a-time completions are bound to pass through en
  /// route to a larger target count -- the count only ever moves up by one
  /// per completion, so it can never jump past 6 without landing on it.
  List<String> drainMilestones(PracticeProvider provider) {
    final keys = <String>[];
    MilestoneEvent? event;
    while ((event = provider.consumePendingMilestone()) != null) {
      keys.add(event!.key);
    }
    return keys;
  }

  test(
    'completing the 6th distinct song queues the songs_6 milestone',
    () async {
      final db = await DatabaseHelper().openDatabaseAtPathForTesting(
        p.join(tempDir.path, 'six.db'),
      );
      for (var id = 1; id <= 6; id++) {
        await db.insert('songs', {'id': id, 'title': 'Song $id'});
      }
      DatabaseHelper().setDatabaseForTesting(db);

      final provider = PracticeProvider(databaseHelper: DatabaseHelper());
      await provider.ready;

      for (var id = 1; id <= 5; id++) {
        await provider.recordCompletion(id, 90, true);
      }
      expect(
        provider.pendingMilestones,
        isEmpty,
        reason: 'no threshold crossed yet at 5 completed songs',
      );

      await provider.recordCompletion(6, 90, true);

      expect(provider.pendingMilestones, hasLength(1));
      expect(provider.pendingMilestones.single.key, 'songs_6');
      expect(await DatabaseHelper().hasMilestone('songs_6'), isTrue);

      await db.close();
    },
  );

  test('a repeated flush for the same completion (e.g. dispose after the '
      'first flush already fired) never re-queues the milestone', () async {
    final db = await DatabaseHelper().openDatabaseAtPathForTesting(
      p.join(tempDir.path, 'repeat.db'),
    );
    for (var id = 1; id <= 6; id++) {
      await db.insert('songs', {'id': id, 'title': 'Song $id'});
    }
    DatabaseHelper().setDatabaseForTesting(db);

    final provider = PracticeProvider(databaseHelper: DatabaseHelper());
    await provider.ready;

    for (var id = 1; id <= 5; id++) {
      await provider.recordCompletion(id, 90, true);
    }
    await provider.recordCompletion(6, 30, true);
    expect(provider.pendingMilestones, hasLength(1));

    // Consume it, as the UI would after showing the sheet.
    final consumed = provider.consumePendingMilestone();
    expect(consumed?.key, 'songs_6');
    expect(provider.pendingMilestones, isEmpty);

    // The trailing dispose()-time flush: same song, same day, still
    // completed=true, more dwell seconds accumulated.
    await provider.recordCompletion(6, 45, true);
    expect(
      provider.pendingMilestones,
      isEmpty,
      reason: 'songs_6 was already recorded -- must not re-queue',
    );

    await db.close();
  });

  test('two overlapping recordCompletion calls for the same completion -- the '
      'real shape of _markCompleteIfNeeded() then dispose() both calling '
      '_flushDwell() fire-and-forget, genuinely in flight at once -- queue '
      'the milestone exactly once, not zero and not twice', () async {
    final db = await DatabaseHelper().openDatabaseAtPathForTesting(
      p.join(tempDir.path, 'concurrent.db'),
    );
    for (var id = 1; id <= 6; id++) {
      await db.insert('songs', {'id': id, 'title': 'Song $id'});
    }
    DatabaseHelper().setDatabaseForTesting(db);

    final provider = PracticeProvider(databaseHelper: DatabaseHelper());
    await provider.ready;

    for (var id = 1; id <= 5; id++) {
      await provider.recordCompletion(id, 90, true);
    }
    expect(provider.pendingMilestones, isEmpty);

    // Deliberately not awaited between calls: both issue their "previous"
    // state reads (`getTotalPracticeDays`/`getCompletedSongCount`/
    // `getArupadaiProgress`) before either call's `recordDwell` write is
    // processed -- the database serializes operations in the order they
    // were issued -- so both capture the same previousCompletedCount=5.
    // This is exactly
    // the `_markCompleteIfNeeded()` -> `_flushDwell()` (fire-and-forget)
    // then later `dispose()` -> `_flushDwell()` (also fire-and-forget)
    // shape in song_detail_screen.dart, not the sequential-await shape
    // the test above covers. If `DatabaseHelper.recordMilestoneIfNew`'s
    // insert-or-ignore protection were ever removed, both calls' pure
    // detection would independently re-derive the songs_6 crossing and
    // this test would see two queued milestones instead of one.
    final first = provider.recordCompletion(6, 30, true);
    final second = provider.recordCompletion(6, 45, true);
    await Future.wait([first, second]);

    expect(
      provider.pendingMilestones,
      hasLength(1),
      reason:
          'exactly one of the two overlapping calls must win the '
          'insert-or-ignore race and queue the milestone -- not zero '
          '(both losing) and not two (both winning)',
    );
    expect(provider.pendingMilestones.single.key, 'songs_6');
    expect(await DatabaseHelper().hasMilestone('songs_6'), isTrue);

    final rows = await db.query(
      'milestones',
      where: 'key = ?',
      whereArgs: ['songs_6'],
    );
    expect(
      rows,
      hasLength(1),
      reason: 'the milestones table itself must never gain a duplicate row',
    );

    await db.close();
  });

  test('completing an abode queues its arupadai milestone independently of '
      'the corpus count', () async {
    final abode = Arupadai.abodes.firstWhere(
      (a) => a.romanizedName == 'thirupparangkundRam',
    );
    final db = await DatabaseHelper().openDatabaseAtPathForTesting(
      p.join(tempDir.path, 'abode.db'),
    );
    for (var i = 0; i < abode.songCount; i++) {
      await db.insert('songs', {
        'id': i + 1,
        'title': 'Song ${i + 1}',
        'place': abode.tamilName,
      });
    }
    DatabaseHelper().setDatabaseForTesting(db);

    final provider = PracticeProvider(databaseHelper: DatabaseHelper());
    await provider.ready;

    for (var id = 1; id < abode.songCount; id++) {
      await provider.recordCompletion(id, 90, true);
    }
    // Completing 13 of 14 songs one at a time necessarily passes through
    // the corpus-wide songs_6 threshold along the way (thirupparangkundRam
    // is the entire corpus in this fixture) -- drain it so it doesn't
    // contaminate the assertion below, which is specifically about the
    // abode-completion milestone.
    expect(drainMilestones(provider), ['songs_6']);

    await provider.recordCompletion(abode.songCount, 90, true);

    expect(provider.pendingMilestones, hasLength(1));
    expect(
      provider.pendingMilestones.single.key,
      'arupadai_thirupparangkundRam',
    );
    expect(provider.pendingMilestones.single.type, MilestoneType.arupadaiAbode);
    expect(
      await DatabaseHelper().hasMilestone('arupadai_thirupparangkundRam'),
      isTrue,
    );

    await db.close();
  });

  test('a single completion that is both a corpus threshold and an abode '
      'completion queues both milestones', () async {
    // pazhamudhirchOlai has 16 songs -- not itself a corpus threshold, so
    // pad the corpus with 5 unrelated completions first: the abode's
    // 16th completion then lands the running total on 21 (a threshold)
    // in the same call that finishes the abode.
    final abode = Arupadai.abodes.firstWhere(
      (a) => a.romanizedName == 'pazhamudhirchOlai',
    );
    final db = await DatabaseHelper().openDatabaseAtPathForTesting(
      p.join(tempDir.path, 'both.db'),
    );
    for (var i = 0; i < abode.songCount; i++) {
      await db.insert('songs', {
        'id': i + 1,
        'title': 'Abode song ${i + 1}',
        'place': abode.tamilName,
      });
    }
    const fillerCount = 5;
    for (var i = 0; i < fillerCount; i++) {
      await db.insert('songs', {
        'id': abode.songCount + i + 1,
        'title': 'Filler song ${i + 1}',
      });
    }
    DatabaseHelper().setDatabaseForTesting(db);

    final provider = PracticeProvider(databaseHelper: DatabaseHelper());
    await provider.ready;

    for (var i = 0; i < fillerCount; i++) {
      await provider.recordCompletion(abode.songCount + i + 1, 90, true);
    }
    for (var id = 1; id < abode.songCount; id++) {
      await provider.recordCompletion(id, 90, true);
    }
    expect(provider.completedCount, abode.songCount - 1 + fillerCount);
    // The running count passes through 6 somewhere in the 20 completions
    // above (single-song completions can't skip over a threshold) --
    // drain it so the final assertion is only about what the *last*
    // completion newly crosses.
    expect(drainMilestones(provider), ['songs_6']);

    await provider.recordCompletion(abode.songCount, 90, true);

    expect(provider.completedCount, 21);
    final keys = provider.pendingMilestones.map((e) => e.key).toSet();
    expect(keys, {'songs_21', 'arupadai_pazhamudhirchOlai'});

    await db.close();
  });

  /// yyyy-MM-dd for [daysAgo] days before today -- mirrors
  /// `PracticeProvider._today()` but for arbitrary past dates, so tests can
  /// pre-populate `practice_days` with distinct historical days without
  /// colliding with "today" (which `recordCompletion` itself writes).
  String isoDaysAgo(int daysAgo) {
    final date = DateTime.now().subtract(Duration(days: daysAgo));
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  group('mandalam (T7, day-48) milestone', () {
    test('a partial, uncompleted dwell that reaches the 48th distinct practice '
        'day queues mandalam_1 -- mandalam detection must not be gated on '
        '`completed`', () async {
      final db = await DatabaseHelper().openDatabaseAtPathForTesting(
        p.join(tempDir.path, 'mandalam_partial.db'),
      );
      await db.insert('songs', {'id': 1, 'title': 'One'});
      // 47 prior distinct practice days, none of them today.
      for (var i = 1; i <= 47; i++) {
        await db.insert('practice_days', {
          'day': isoDaysAgo(i),
          'songs_completed': 0,
          'verse_seen': 0,
        });
      }
      DatabaseHelper().setDatabaseForTesting(db);

      final provider = PracticeProvider(databaseHelper: DatabaseHelper());
      await provider.ready;
      expect(provider.totalDays, 47);

      // A partial dwell -- never completes the song -- still creates
      // today's practice_days row, landing the total on 48.
      await provider.recordCompletion(1, 30, false);

      expect(provider.totalDays, 48);
      expect(provider.pendingMilestones, hasLength(1));
      expect(provider.pendingMilestones.single.key, 'mandalam_1');
      expect(provider.pendingMilestones.single.type, MilestoneType.mandalam);
      expect(await DatabaseHelper().hasMilestone('mandalam_1'), isTrue);

      await db.close();
    });

    test(
      'does not queue mandalam_1 while still short of the 48th practice day',
      () async {
        final db = await DatabaseHelper().openDatabaseAtPathForTesting(
          p.join(tempDir.path, 'mandalam_short.db'),
        );
        await db.insert('songs', {'id': 1, 'title': 'One'});
        for (var i = 1; i <= 40; i++) {
          await db.insert('practice_days', {
            'day': isoDaysAgo(i),
            'songs_completed': 0,
            'verse_seen': 0,
          });
        }
        DatabaseHelper().setDatabaseForTesting(db);

        final provider = PracticeProvider(databaseHelper: DatabaseHelper());
        await provider.ready;

        await provider.recordCompletion(1, 30, false);

        expect(provider.totalDays, 41);
        expect(provider.pendingMilestones, isEmpty);

        await db.close();
      },
    );

    test(
      'a completion that both finishes a song-count threshold and reaches '
      'the 48th practice day queues both milestones -- neither is lost',
      () async {
        final db = await DatabaseHelper().openDatabaseAtPathForTesting(
          p.join(tempDir.path, 'mandalam_and_corpus.db'),
        );
        for (var id = 1; id <= 6; id++) {
          await db.insert('songs', {'id': id, 'title': 'Song $id'});
        }
        // 5 songs already completed, each on its own distinct past day --
        // seeds previousCompletedCount=5 and contributes 5 of the 47 prior
        // practice days, without going through the provider (which would
        // always write "today", not a past day).
        for (var id = 1; id <= 5; id++) {
          final day = isoDaysAgo(id);
          await db.insert('reading_log', {
            'song_id': id,
            'read_on': day,
            'dwell_seconds': 90,
            'completed': 1,
          });
          await db.insert('practice_days', {
            'day': day,
            'songs_completed': 1,
            'verse_seen': 0,
          });
        }
        // 42 more prior practice-only days (no completions) round the
        // prior total to 47 -- one short of a mandalam.
        for (var i = 6; i <= 47; i++) {
          await db.insert('practice_days', {
            'day': isoDaysAgo(i),
            'songs_completed': 0,
            'verse_seen': 0,
          });
        }
        DatabaseHelper().setDatabaseForTesting(db);

        final provider = PracticeProvider(databaseHelper: DatabaseHelper());
        await provider.ready;
        expect(provider.completedCount, 5);
        expect(provider.totalDays, 47);

        // The single completion of song 6, today, crosses both thresholds
        // at once: completedCount 5 -> 6 (songs_6) and totalDays 47 -> 48
        // (mandalam_1).
        await provider.recordCompletion(6, 90, true);

        expect(provider.completedCount, 6);
        expect(provider.totalDays, 48);
        final keys = provider.pendingMilestones.map((e) => e.key).toSet();
        expect(keys, {'songs_6', 'mandalam_1'});

        await db.close();
      },
    );
  });
}
