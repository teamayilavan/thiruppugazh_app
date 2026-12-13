import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';

import '../support/test_db.dart';

/// What the rescue carries from a set-aside database into the new one.
void main() {
  test(
    'favorites are carried over and rows of unknown songs are not',
    () async {
      final db = await openTestDatabase(version: 7, songIds: [1, 2]);
      final dir = Directory.systemTemp.createTempSync('rescue_rows');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/old.db';
      final old = await databaseFactoryFfi.openDatabase(path);
      await old.execute(
        'CREATE TABLE songs(id INTEGER PRIMARY KEY, is_favorite INTEGER)',
      );
      await old.execute(
        'CREATE TABLE notes(id INTEGER PRIMARY KEY, song_id INTEGER, '
        'content TEXT, created_at TEXT, updated_at TEXT)',
      );
      await old.insert('songs', {'id': 1, 'is_favorite': 0});
      await old.insert('songs', {'id': 2, 'is_favorite': 1});
      for (final song in [2, 99]) {
        await old.insert('notes', {
          'song_id': song,
          'content': 'note $song',
          'created_at': '2026-01-01',
          'updated_at': '2026-01-01',
        });
      }
      await old.close();

      expect(await DatabaseHelper().rescueUserData(db, path), isTrue);

      final favorites = await db.query('songs', where: 'is_favorite = 1');
      expect([for (final s in favorites) s['id']], [2]);
      final notes = await db.query('notes');
      expect([for (final n in notes) n['content']], ['note 2']);
    },
  );
}
