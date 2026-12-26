import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/database/database_schema.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/backup_service.dart';

import '../support/test_db.dart';

void main() {
  final helper = DatabaseHelper();
  final service = BackupService();

  LearnedMark mark(int song, String on, {int first = 0, int last = 3}) =>
      LearnedMark(
        songId: song,
        firstVerse: first,
        lastVerse: last,
        reachedOn: on,
      );

  Future<List<Object>> marks() async => [
    for (final m in await helper.getLearnedMarks()) m.toMap(),
  ];

  group('migration', () {
    Future<Database> openAsV8({required bool withTable}) async {
      TestWidgetsFlutterBinding.ensureInitialized();
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dir = Directory.systemTemp.createTempSync('marks');
      DatabaseHelper.resetForTesting();
      await databaseFactoryFfi.setDatabasesPath(dir.path);
      final seed = await databaseFactoryFfi.openDatabase(
        '${dir.path}/thiruppugazh.db',
      );
      await DatabaseSchema.initializeSchema(seed);
      await seed.execute('DROP TABLE learned_marks');
      for (final id in [1, 2]) {
        await seed.insert('songs', {'id': id, 'title': 'song $id'});
      }
      await seed.insert('learning_songs', {
        'song_id': 1,
        'added_at': '2027-01-01T00:00:00.000',
      });
      await seed.insert('verse_progress', {
        'song_id': 1,
        'verse_index': 0,
        'verse_hash': 'f1:00000000',
        'box': 3,
        'due_on': '2027-01-20',
        'introduced_at': '2027-01-01T00:00:00.000',
        'reviews': 2,
      });
      if (withTable) {
        await DatabaseSchema.createLearnedMarksTable(seed);
      }
      await seed.execute('PRAGMA user_version = 8');
      await seed.close();
      final db = await DatabaseHelper().database;
      addTearDown(() async {
        await db.close();
        DatabaseHelper.resetForTesting();
        dir.deleteSync(recursive: true);
      });
      return db;
    }

    test('v8 to v9 adds the table and keeps the learning data', () async {
      final db = await openAsV8(withTable: false);
      expect(await db.getVersion(), AppConstants.dbVersion);
      expect(await db.query('learned_marks'), isEmpty);
      expect(await db.query('learning_songs'), hasLength(1));
      expect(await db.query('verse_progress'), hasLength(1));
    });

    test('running the migration again changes nothing', () async {
      final db = await openAsV8(withTable: false);
      await helper.saveLearnedMarkIfEarlier(mark(1, '2027-02-01'));
      await DatabaseSchema.migrateToV9(db);
      await DatabaseSchema.migrateToV9(db);
      expect(await marks(), [mark(1, '2027-02-01').toMap()]);
    });

    test('a database that already has the table opens as before', () async {
      final db = await openAsV8(withTable: true);
      expect(await db.getVersion(), AppConstants.dbVersion);
    });
  });

  group('marks', () {
    test('the earlier day wins and a mark outlives its song', () async {
      await openTestDatabase();
      await helper.insertLearningSongIfAbsent(
        LearningSong(songId: 1, addedAt: DateTime(2027, 1, 1)),
      );
      await helper.saveLearnedMarkIfEarlier(mark(1, '2027-02-10'));
      await helper.saveLearnedMarkIfEarlier(mark(1, '2027-02-20'));
      expect(await marks(), [mark(1, '2027-02-10').toMap()]);
      await helper.saveLearnedMarkIfEarlier(mark(1, '2027-02-05'));
      expect(await marks(), [mark(1, '2027-02-05').toMap()]);

      await helper.deleteLearningSong(1);
      expect(await marks(), [mark(1, '2027-02-05').toMap()]);
    });

    test('a bad row is left out, not fatal', () async {
      final db = await openTestDatabase();
      await db.insert('learned_marks', {
        'song_id': 1,
        'first_verse': 0,
        'last_verse': 3,
        'reached_on': 'yesterday',
      });
      await helper.saveLearnedMarkIfEarlier(mark(2, '2027-02-01'));
      expect(await marks(), [mark(2, '2027-02-01').toMap()]);
    });
  });

  group('backup', () {
    test('marks are exported and restored once, earlier day wins', () async {
      await openTestDatabase();
      await helper.saveLearnedMarkIfEarlier(mark(1, '2027-02-10'));
      await helper.saveLearnedMarkIfEarlier(mark(2, '2027-03-01'));
      final backup = await service.buildBackupJson();
      expect(backup['version'], 1);
      expect(backup['learned_marks'], hasLength(2));

      final db = await helper.database;
      await db.delete('learned_marks');
      validateBackupMap(backup);
      await service.applyImport(backup);
      final restored = await marks();
      expect(restored, hasLength(2));
      await service.applyImport(backup);
      expect(await marks(), restored);

      // A backup from another phone with an earlier day moves it earlier.
      final other = Map<String, dynamic>.from(backup)
        ..['learned_marks'] = [mark(1, '2027-01-15').toMap()];
      await service.applyImport(other);
      expect((await marks()).first, mark(1, '2027-01-15').toMap());
    });

    test(
      'bad rows and unknown songs are skipped; old backups import',
      () async {
        await openTestDatabase();
        final backup = <String, dynamic>{
          'version': 1,
          'favorites': <int>[],
          'categories': <Object>[],
          'learned_marks': [
            mark(1, '2027-02-10').toMap(),
            mark(999, '2027-02-10').toMap(),
            {
              'song_id': 2,
              'first_verse': 0,
              'last_verse': 3,
              'reached_on': 'x',
            },
            'junk',
          ],
        };
        await service.applyImport(backup);
        expect(await marks(), [mark(1, '2027-02-10').toMap()]);

        backup.remove('learned_marks');
        await service.applyImport(backup);
        expect(await marks(), hasLength(1));
      },
    );

    test('an oversized or non-list learned_marks is refused', () {
      Map<String, dynamic> with_(Object v) => {
        'version': 1,
        'favorites': <int>[],
        'categories': <Object>[],
        'learned_marks': v,
      };
      expect(() => validateBackupMap(with_('x')), throwsFormatException);
      expect(
        () =>
            validateBackupMap(with_(List.filled(maxBackupLearningRows + 1, 0))),
        throwsFormatException,
      );
    });
  });
}
