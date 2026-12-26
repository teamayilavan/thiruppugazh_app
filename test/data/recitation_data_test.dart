import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/database/database_schema.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/backup_service.dart';

import '../support/test_db.dart';

/// Counts the rows read through it.
class _CountingExecutor implements DatabaseExecutor {
  _CountingExecutor(this._db);
  final DatabaseExecutor _db;
  int rowsRead = 0;

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final rows = await _db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    rowsRead += rows.length;
    return rows;
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) => _db.insert(table, values, conflictAlgorithm: conflictAlgorithm);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final helper = DatabaseHelper();
  final service = BackupService();

  SongRecitation recitation({
    int song = 1,
    int box = 4,
    String? passed,
    DateTime? reviewed,
  }) => SongRecitation(
    songId: song,
    box: box,
    dueOn: '2027-02-01',
    passedOn: passed,
    lastReviewedAt: reviewed,
    reviews: 1,
  );

  Future<void> learn(int song) => helper.insertLearningSongIfAbsent(
    LearningSong(songId: song, addedAt: DateTime(2027, 1, 1)),
  );

  Future<List<Object>> all() async => [
    for (final r in await helper.getSongRecitations()) r.toMap(),
  ];

  test('is saved over, goes with its song, and ignores a bad row', () async {
    final db = await openTestDatabase();
    await learn(1);
    await learn(2);
    await helper.saveSongRecitation(recitation());
    await helper.saveSongRecitation(recitation(box: 5));
    await helper.saveSongRecitation(recitation(song: 2));
    expect((await helper.getSongRecitations()).map((r) => r.box), [5, 4]);
    await helper.deleteLearningSong(1);
    expect(await helper.getSongRecitations(), hasLength(1));
    await db.update('song_recitations', {'box': 99});
    expect(await helper.getSongRecitations(), isEmpty);
  });

  test('a v9 database gains the table and keeps its rows', () async {
    final db = await openTestDatabase();
    await learn(1);
    await db.execute('DROP TABLE song_recitations');
    await DatabaseSchema.migrateToV10(db);
    await DatabaseSchema.migrateToV10(db);
    expect(await helper.getSongRecitations(), isEmpty);
    expect(await helper.getLearningSongs(), hasLength(1));
  });

  test('backup restores it once; the later practice wins', () async {
    final db = await openTestDatabase();
    await learn(1);
    await helper.saveSongRecitation(
      recitation(passed: '2027-01-05', reviewed: DateTime(2027, 1, 5)),
    );
    final backup = await service.buildBackupJson();
    expect(backup['version'], 1);
    expect(backup['song_recitations'], hasLength(1));
    final saved = await all();

    await db.delete('song_recitations');
    validateBackupMap(backup);
    await service.applyImport(backup);
    await service.applyImport(backup);
    expect(await all(), saved);

    // A later slip here is not undone by the older backup.
    await helper.saveSongRecitation(
      recitation(box: 2, reviewed: DateTime(2027, 1, 9)),
    );
    await service.applyImport(backup);
    final merged = (await helper.getSongRecitations()).single;
    expect((merged.box, merged.passedOn), (2, '2027-01-05'));
  });

  test('importing one reads only its own song, and leaves the rest', () async {
    final db = await openTestDatabase();
    for (final song in [1, 2, 3]) {
      await learn(song);
      await helper.saveSongRecitation(recitation(song: song));
    }
    // Reading them all each time made a long list slow to import.
    final executor = _CountingExecutor(db);
    await helper.importSongRecitation(
      recitation(song: 2, box: 5, reviewed: DateTime(2027, 1, 9)),
      executor: executor,
    );
    expect(executor.rowsRead, 1);
    expect((await helper.getSongRecitations()).map((r) => r.box), [4, 5, 4]);
  });

  test('bad rows, unknown songs and old backups are fine', () async {
    await openTestDatabase();
    await learn(1);
    final backup = <String, dynamic>{
      'version': 1,
      'favorites': <int>[],
      'categories': <Object>[],
      'song_recitations': [
        recitation().toMap(),
        recitation(song: 999).toMap(),
        'junk',
      ],
    };
    await service.applyImport(backup);
    expect(await all(), hasLength(1));
    backup.remove('song_recitations');
    await service.applyImport(backup);
    expect(await all(), hasLength(1));
    expect(
      () => validateBackupMap({...backup, 'song_recitations': 'x'}),
      throwsFormatException,
    );
  });
}
