import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/providers/practice_provider.dart';
import 'package:thiruppugazh/services/backup_service.dart';

/// A backup restored mid-session (e.g. moving to a new phone) followed by
/// the next completion. The imported history is genuine but *older*: it
/// must never surface as a burst of milestones "achieved today", while a
/// threshold the new completion genuinely crosses must still fire.
///
/// The backups built here carry no `milestones` rows -- the realistic
/// shape of a backup exported before milestone detection existed
/// (v1.5.0), which is exactly the case where nothing in the DB's
/// insert-or-ignore guard would have suppressed a false burst.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync(
      'thiruppugazh_backup_import_test_',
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

  String isoDaysAgo(int daysAgo) {
    final date = DateTime.now().subtract(Duration(days: daysAgo));
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// A v2 backup map with [completedSongs] songs (ids 1..n) completed,
  /// spread round-robin over [practiceDays] distinct past days (none of
  /// them today), and no milestones.
  Map<String, dynamic> backupMap({
    required int completedSongs,
    required int practiceDays,
  }) {
    return {
      'version': 2,
      'favorites': <int>[],
      'categories': <Map<String, dynamic>>[],
      'reading_log': [
        for (var id = 1; id <= completedSongs; id++)
          {
            'song_id': id,
            'read_on': isoDaysAgo(1 + (id - 1) % practiceDays),
            'dwell_seconds': 120,
            'completed': 1,
          },
      ],
      'practice_days': [
        for (var i = 1; i <= practiceDays; i++)
          {'day': isoDaysAgo(i), 'songs_completed': 1, 'verse_seen': 0},
      ],
      'milestones': <Map<String, dynamic>>[],
    };
  }

  /// Opens a fresh DB with [songCount] songs and a [PracticeProvider]
  /// whose cache has loaded the (empty) pre-import state.
  Future<(Database, PracticeProvider)> freshSession(
    String name,
    int songCount,
  ) async {
    final db = await DatabaseHelper().openDatabaseAtPathForTesting(
      p.join(tempDir.path, name),
    );
    final batch = db.batch();
    for (var id = 1; id <= songCount; id++) {
      batch.insert('songs', {'id': id, 'title': 'Song $id'});
    }
    await batch.commit(noResult: true);
    DatabaseHelper().setDatabaseForTesting(db);

    final provider = PracticeProvider(databaseHelper: DatabaseHelper());
    await provider.ready;
    expect(provider.completedCount, 0);
    expect(provider.totalDays, 0);
    return (db, provider);
  }

  test('completing one song after a mid-session import fires no milestone '
      'for the imported history (no false burst)', () async {
    final (db, provider) = await freshSession('burst.db', 301);

    // Restore without telling the provider -- the stale-cache half of the
    // bug, isolated from the importer's own refresh.
    await BackupService(
      databaseHelper: DatabaseHelper(),
    ).restoreFromMap(backupMap(completedSongs: 300, practiceDays: 60));

    await provider.recordCompletion(301, 120, true);

    expect(provider.completedCount, 301);
    expect(provider.totalDays, 61);
    expect(
      provider.pendingMilestones.map((e) => e.key),
      isEmpty,
      reason:
          '300 -> 301 songs and 60 -> 61 days cross no threshold; the '
          'imported history must not be re-read as "achieved today"',
    );
    expect(
      await db.query('milestones'),
      isEmpty,
      reason: 'nothing may be stamped with today\'s date either',
    );

    await db.close();
  });

  test('a threshold the new completion genuinely crosses right after an '
      'import still fires -- and only that one', () async {
    final (db, provider) = await freshSession('genuine.db', 216);

    // 215 songs over 47 days: the next completion today is both the
    // 216th song and the 48th practice day.
    await BackupService(
      databaseHelper: DatabaseHelper(),
    ).restoreFromMap(backupMap(completedSongs: 215, practiceDays: 47));

    await provider.recordCompletion(216, 120, true);

    expect(provider.pendingMilestones.map((e) => e.key).toSet(), {
      'songs_216',
      'mandalam_1',
    });

    await db.close();
  });

  test('the importer refreshes PracticeProvider, so its cached numbers match '
      'the restored history immediately', () async {
    final (db, provider) = await freshSession('refresh.db', 300);

    await BackupService(databaseHelper: DatabaseHelper()).restoreFromMap(
      backupMap(completedSongs: 300, practiceDays: 60),
      practiceProvider: provider,
    );

    expect(provider.completedCount, 300);
    expect(provider.totalDays, 60);
    expect(provider.pendingMilestones, isEmpty);

    await db.close();
  });

  test('ordinary completions with no import still fire each threshold as '
      'it is crossed', () async {
    final (db, provider) = await freshSession('ordinary.db', 21);

    final fired = <String>[];
    for (var id = 1; id <= 21; id++) {
      await provider.recordCompletion(id, 120, true);
      fired.addAll(provider.pendingMilestones.map((e) => e.key));
      while (provider.consumePendingMilestone() != null) {}
    }

    expect(fired, ['songs_6', 'songs_21']);

    await db.close();
  });
}
