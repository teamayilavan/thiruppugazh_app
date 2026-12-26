import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/services/backup_service.dart';

import '../support/test_db.dart';

void main() {
  final helper = DatabaseHelper();
  final service = BackupService();

  Map<String, dynamic> oldBackup() => {
    'version': 1,
    'favorites': <int>[],
    'categories': <Object>[],
  };

  test('a v10 install without the table gets it on open', () async {
    // openTestDatabase seeds a database without it.
    await openTestDatabase(version: 10);
    await helper.setPrayerFavorite('1', true);
    expect(await helper.getPrayerFavoriteKeys(), {'1'});
    await helper.setPrayerFavorite('1', false);
    expect(await helper.getPrayerFavoriteKeys(), isEmpty);
  });

  test('prayer favorites survive export, removal and import', () async {
    await openTestDatabase();
    await helper.setPrayerFavorite('1', true);
    await helper.setPrayerFavorite('2b', true);
    final backup = await service.buildBackupJson();
    expect(backup['version'], 1);
    await helper.setPrayerFavorite('1', false);
    await helper.setPrayerFavorite('2b', false);

    validateBackupMap(backup);
    await service.applyImport(backup);
    await service.applyImport(backup);
    expect(await helper.getPrayerFavorites(), backup['prayer_favorites']);
  });

  test('an old backup leaves them alone and bad rows are skipped', () async {
    await openTestDatabase();
    await helper.setPrayerFavorite('1', true);
    await service.applyImport(oldBackup());
    await service.applyImport({
      ...oldBackup(),
      'prayer_favorites': [
        'rubbish',
        {'prayer_key': 5},
        {'prayer_key': ''},
        {'prayer_key': '3', 'created_at': '2026-01-01T00:00:00.000'},
      ],
    });
    expect(await helper.getPrayerFavoriteKeys(), {'1', '3'});
  });

  test('a wrongly typed list is refused', () {
    expect(
      () => validateBackupMap({...oldBackup(), 'prayer_favorites': 'no'}),
      throwsFormatException,
    );
  });

  test('the rescue carries them over', () async {
    final db = await openTestDatabase(version: 10);
    final dir = Directory.systemTemp.createTempSync('rescue_prayers');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/old.db';
    final old = await databaseFactoryFfi.openDatabase(path);
    await old.execute(
      'CREATE TABLE prayer_favorites(prayer_key TEXT PRIMARY KEY, '
      'created_at TEXT NOT NULL)',
    );
    await old.insert('prayer_favorites', {
      'prayer_key': '7',
      'created_at': '2026-01-01',
    });
    await old.close();
    await helper.rescueUserData(db, path);
    expect(await helper.getPrayerFavoriteKeys(), {'7'});
  });
}
