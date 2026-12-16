import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/database/database_schema.dart';

/// Learning progress is rescued from a database that has to be replaced.
void main() {
  test('a replaced database keeps the learning list and progress', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('recover_learning');
    DatabaseHelper.resetForTesting();
    await databaseFactoryFfi.setDatabasesPath(dir.path);

    // Unusable (no songs), with the user's rows still in it.
    final seed = await databaseFactoryFfi.openDatabase(
      '${dir.path}/thiruppugazh.db',
    );
    await DatabaseSchema.initializeSchema(seed);
    await seed.insert('learning_songs', {
      'song_id': 7,
      'added_at': '2027-01-01T00:00:00.000',
    });
    await seed.insert('verse_progress', {
      'song_id': 7,
      'verse_index': 0,
      'verse_hash': 'f1:00000000',
      'box': 4,
      'due_on': '2027-02-01',
      'introduced_at': '2027-01-01T00:00:00.000',
    });
    await seed.insert('learned_marks', {
      'song_id': 7,
      'first_verse': 0,
      'last_verse': 7,
      'reached_on': '2027-02-01',
    });
    await seed.insert('song_recitations', {
      'song_id': 7,
      'box': 5,
      'due_on': '2027-03-01',
      'passed_on': '2027-02-01',
    });
    await seed.execute('PRAGMA user_version = 7');
    await seed.close();

    final helper = DatabaseHelper();
    final db = await helper.database;
    addTearDown(() async {
      await db.close();
      DatabaseHelper.resetForTesting();
      dir.deleteSync(recursive: true);
    });

    expect((helper.wasRecovered, helper.userDataRescued), (true, true));
    expect((await helper.getLearningSongs()).single.songId, 7);
    expect((await helper.getVerseProgress()).single.box, 4);
    expect((await helper.getLearnedMarks()).single.reachedOn, '2027-02-01');
    expect((await helper.getSongRecitations()).single.box, 5);
  });
}
