import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/database/database_schema.dart';

/// Opens the app's database on a throwaway copy holding [songIds], as an
/// install at [version] would have it, and closes and deletes it afterwards.
Future<Database> openTestDatabase({
  int version = 6,
  List<int> songIds = const [1, 2, 3],
}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final dir = Directory.systemTemp.createTempSync('learn');
  DatabaseHelper.resetForTesting();
  await databaseFactoryFfi.setDatabasesPath(dir.path);
  final seed = await databaseFactoryFfi.openDatabase(
    '${dir.path}/thiruppugazh.db',
  );
  // The schema as a 1.9 install has it: everything but the learning tables.
  await DatabaseSchema.initializeSchema(seed);
  await seed.execute('DROP TABLE verse_progress');
  await seed.execute('DROP TABLE learning_songs');
  await seed.execute('DROP TABLE IF EXISTS prayer_favorites');
  for (final id in songIds) {
    await seed.insert('songs', {'id': id, 'title': 'song $id'});
  }
  await seed.execute('PRAGMA user_version = $version');
  await seed.close();
  final db = await DatabaseHelper().database;
  addTearDown(() async {
    await db.close();
    DatabaseHelper.resetForTesting();
    dir.deleteSync(recursive: true);
  });
  return db;
}
