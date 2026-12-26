import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';

/// v8 corrects song text (docs/data-audit-2026-12-12.md) without touching
/// anything the user owns, and an upgraded install must end up with exactly
/// the song text of a fresh one.
const _v7Commit = '0c75b2a'; // last bundled DB before the v8 text fixes.

Future<List<int>?> _oldBundledDb() async {
  try {
    final r = await Process.run('git', [
      'show',
      '$_v7Commit:assets/thiruppugazh.db',
    ], stdoutEncoding: null);
    if (r.exitCode != 0) return null;
    final bytes = r.stdout as List<int>;
    return bytes.isEmpty ? null : bytes;
  } catch (_) {
    return null;
  }
}

Future<String> _patch() => File('assets/song_fixes_v8.json').readAsString();

const _templeQuery =
    'SELECT name, song_count, english_name FROM temples ORDER BY name';

Future<Database> _openOld(Directory dir) async {
  final bytes = await _oldBundledDb();
  if (bytes == null) {
    throw StateError('git history for $_v7Commit not available');
  }
  final file = File('${dir.path}/old.db')..writeAsBytesSync(bytes);
  return databaseFactoryFfi.openDatabase(file.path);
}

void main() {
  sqfliteFfiInit();

  late Database bundled;
  setUpAll(() async {
    bundled = await databaseFactoryFfi.openDatabase(
      File('assets/thiruppugazh.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
  });
  tearDownAll(() => bundled.close());

  group('the bundled database after the fixes', () {
    test('has the letters once missing from the meanings', () async {
      const words = {
        157: 'ராஜஸ, தாமஸமாகிய',
        223: 'ஸஹஸ்ராரத்தில்',
        556: '(ரஸா)',
        1047: 'சரியையோ',
        1053: 'ஆதிசேஷன்',
        1318: '(சஹ் + அகம்)',
      };
      for (final MapEntry(key: id, value: word) in words.entries) {
        final row = (await bundled.query(
          'songs',
          where: 'id = ?',
          whereArgs: [id],
        )).single;
        for (final column in ['meanings', 'pathavurai', 'search_content']) {
          expect(row[column], contains(word), reason: '$id $column');
        }
      }
    });

    test(
      'has no other song\'s word-split or tune pattern in English lyrics',
      () async {
        for (final id in [9, 67, 808, 818, 962, 1048]) {
          final row = (await bundled.query(
            'songs',
            where: 'id = ?',
            whereArgs: [id],
          )).single;
          expect(
            row['mayuragiri_english_lyrics_separated'],
            isNull,
            reason: 'song $id',
          );
        }
        // 7 and 8 have their own since 26 December 2026.
        for (final (id, start) in [(7, 'arukku'), (8, 'unai thinam')]) {
          final row = (await bundled.query(
            'songs',
            where: 'id = ?',
            whereArgs: [id],
          )).single;
          expect(
            row['mayuragiri_english_lyrics_separated'],
            startsWith('["$start'),
          );
        }
        // 1046 keeps its (right) romanised word-split.
        final s1046 = (await bundled.query('songs', where: 'id = 1046')).single;
        expect(s1046['mayuragiri_english_lyrics_separated'], isNotNull);

        for (final id in [311, 340, 444, 454, 500, 1150, 1305]) {
          final row = (await bundled.query(
            'songs',
            where: 'id = ?',
            whereArgs: [id],
          )).single;
          final english =
              (jsonDecode(row['english_lyrics_list'] as String) as List)
                  .cast<String>();
          final tamil = (jsonDecode(row['lyrics_list'] as String) as List)
              .cast<String>();
          expect(english.length, tamil.length, reason: 'song $id');
          expect(
            english.any((l) => l.contains('Song') && l.contains('...')),
            isFalse,
          );
        }
      },
    );

    test('has the letter once missing from the lyrics of 179', () async {
      final row = (await bundled.query('songs', where: 'id = 179')).single;
      for (final column in [
        'lyrics',
        'lyrics_list',
        'words',
        'patham',
        'search_content',
      ]) {
        expect(row[column], contains('புகழ் ஸாமீ நமோநம'), reason: column);
      }
    });

    test('the word-splits added later belong to their own songs', () async {
      final sources =
          jsonDecode(File('scripts/word_splits.json').readAsStringSync())
              as Map<String, dynamic>;
      final added = {
        for (final songs in sources.values) ...(songs as Map<String, dynamic>),
      };
      expect(added, hasLength(33));
      // Letters without vowel signs, in fours: splitting a word changes few.
      Set<String> fours(Iterable<String> lines) {
        final letters = lines.join().replaceAll(
          RegExp(r'[^\u0B85-\u0BB9]'),
          '',
        );
        return {
          for (var i = 0; i + 4 <= letters.length; i++)
            letters.substring(i, i + 4),
        };
      }

      final lyrics = {
        for (final row in await bundled.query('songs'))
          '${row['id']}': fours(
            (jsonDecode(row['lyrics_list'] as String) as List).cast<String>(),
          ),
      };
      for (final MapEntry(key: id, value: lines) in added.entries) {
        final row = (await bundled.query(
          'songs',
          where: 'id = ?',
          whereArgs: [int.parse(id)],
        )).single;
        expect(
          jsonDecode(row['mayuragiri_lyrics_separated'] as String),
          lines,
          reason: 'song $id',
        );
        final split = fours((lines as List).cast<String>());
        final closest = lyrics.entries.reduce(
          (a, b) =>
              split.intersection(a.value).length >=
                  split.intersection(b.value).length
              ? a
              : b,
        );
        expect(closest.key, id, reason: 'song $id has the text of another');
      }
    });

    test(
      'has no placeholder, stray marks, carriage returns or odd spaces',
      () async {
        for (final id in [1335, 1336, 1337, 1338, 1339, 1340]) {
          final row = (await bundled.query(
            'songs',
            where: 'id = ?',
            whereArgs: [id],
          )).single;
          expect(row['english_words'], isNull, reason: 'song $id');
        }
        final all = await bundled.query('songs');
        for (final row in all) {
          final id = row['id'];
          for (final col in ['words', 'meanings', 'pathavurai', 'patham']) {
            expect(
              (row[col] as String?) ?? '',
              isNot(contains('\r')),
              reason: '$col of $id',
            );
          }
          for (final col in [
            'mayuragiri_lyrics_separated',
            'mayuragiri_english_lyrics_separated',
          ]) {
            expect(
              (row[col] as String?) ?? '',
              isNot(contains('*')),
              reason: '$col of $id',
            );
          }
          expect(
            (row['place'] as String?) ?? '',
            isNot(contains('\u00a0')),
            reason: 'place of $id',
          );
        }
        expect(
          (await bundled.query(
            'songs',
            where: 'id = 786',
          )).single['mayuragiri_lyrics_separated'],
          isNot(contains('call Giri')),
        );
        expect(
          (await bundled.query(
            'songs',
            where: 'id = 1068',
          )).single['mayuragiri_lyrics_separated'],
          isNot(contains('.x')),
        );
      },
    );

    test('lists Virinjipuram once, with all five songs', () async {
      final rows = await bundled.query(
        'temples',
        where: "name LIKE 'விரிஞ்சிபுரம்%'",
      );
      expect(rows, hasLength(1));
      expect(rows.single['name'], 'விரிஞ்சிபுரம்');
      expect(rows.single['song_count'], 5);
      expect(
        await bundled.rawQuery(
          "SELECT 1 FROM temples WHERE name LIKE '%' || char(160) || '%'",
        ),
        isEmpty,
      );
    });

    test(
      'every temple count matches its songs, and song count is unchanged',
      () async {
        expect(
          (await bundled.rawQuery('SELECT COUNT(*) c FROM songs')).single['c'],
          1340,
        );
        final bad = await bundled.rawQuery(
          'SELECT t.name FROM temples t WHERE t.song_count != '
          '(SELECT COUNT(*) FROM songs s WHERE s.place = t.name)',
        );
        expect(bad, isEmpty);
      },
    );
  });

  group('migrateToV8 on an installed v7 database', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('v8'));
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'ends with exactly the song text and temples of a fresh install',
      () async {
        if (await _oldBundledDb() == null) {
          markTestSkipped('git history for $_v7Commit not available');
          return;
        }
        final db = await _openOld(dir);
        await DatabaseHelper().migrateToV8(db, loadPatch: _patch);
        expect(
          await db.query('songs', orderBy: 'id'),
          await bundled.query('songs', orderBy: 'id'),
        );
        expect(
          await db.rawQuery(_templeQuery),
          await bundled.rawQuery(_templeQuery),
        );
        await db.close();
      },
    );

    test('is idempotent', () async {
      if (await _oldBundledDb() == null) {
        markTestSkipped('git history for $_v7Commit not available');
        return;
      }
      final db = await _openOld(dir);
      await DatabaseHelper().migrateToV8(db, loadPatch: _patch);
      final songs = await db.query('songs', orderBy: 'id');
      final temples = await db.rawQuery(_templeQuery);
      await DatabaseHelper().migrateToV8(db, loadPatch: _patch);
      expect(await db.query('songs', orderBy: 'id'), songs);
      expect(await db.rawQuery(_templeQuery), temples);
      await db.close();
    });

    test(
      'keeps favorites, categories, notes and highlights on corrected songs',
      () async {
        if (await _oldBundledDb() == null) {
          markTestSkipped('git history for $_v7Commit not available');
          return;
        }
        final db = await _openOld(dir);
        // 311 (English tune), 7 (word-split), 1335 (placeholder), 669 (both).
        await db.rawUpdate(
          'UPDATE songs SET is_favorite = 1 WHERE id IN (311, 7, 1335, 669)',
        );
        final cat = await db.insert('categories', {'name': 'My chants'});
        for (final id in [311, 7, 669]) {
          await db.insert('song_categories', {
            'song_id': id,
            'category_id': cat,
          });
          await db.insert('notes', {
            'song_id': id,
            'content': 'note $id',
            'created_at': '2026-01-01T00:00:00.000',
            'updated_at': '2026-01-01T00:00:00.000',
          });
          await db.insert('highlights', {
            'song_id': id,
            'verse_index': 1,
            'text_content': 'verse',
            'created_at': '2026-01-01T00:00:00.000',
          });
        }
        Future<List<Object?>> snapshot() async => [
          await db.query('categories', orderBy: 'id'),
          await db.query('song_categories', orderBy: 'song_id'),
          await db.query('notes', orderBy: 'id'),
          await db.query('highlights', orderBy: 'id'),
          await db.rawQuery(
            'SELECT id FROM songs WHERE is_favorite = 1 ORDER BY id',
          ),
        ];
        final before = await snapshot();
        await DatabaseHelper().migrateToV8(db, loadPatch: _patch);
        expect(await snapshot(), before);
        await db.close();
      },
    );

    test('a broken patch changes nothing and does not throw', () async {
      if (await _oldBundledDb() == null) {
        markTestSkipped('git history for $_v7Commit not available');
        return;
      }
      final db = await _openOld(dir);
      final before = await db.query('songs', orderBy: 'id');
      await DatabaseHelper().migrateToV8(db, loadPatch: () async => 'not json');
      expect(await db.query('songs', orderBy: 'id'), before);
      await db.close();
    });

    test('merges a temple into the existing one and re-counts', () async {
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await db.execute(
        'CREATE TABLE songs(id INTEGER PRIMARY KEY, place TEXT)',
      );
      await db.execute(
        'CREATE TABLE temples(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, song_count INTEGER DEFAULT 0, english_name TEXT)',
      );
      await db.insert('songs', {'id': 1, 'place': 'A'});
      await db.insert('songs', {'id': 2, 'place': 'A'});
      await db.insert('songs', {'id': 3, 'place': 'A'});
      await db.insert('temples', {
        'name': 'A',
        'song_count': 1,
        'english_name': 'a',
      });
      await db.insert('temples', {
        'name': 'A*',
        'song_count': 2,
        'english_name': 'a*',
      });
      await DatabaseHelper().migrateToV8(
        db,
        loadPatch: () async => jsonEncode({
          'songs': <String, dynamic>{},
          'temples': [
            {'from': 'A*', 'to': 'A', 'english_name': 'a'},
          ],
        }),
      );
      expect(await db.rawQuery(_templeQuery), [
        {'name': 'A', 'song_count': 3, 'english_name': 'a'},
      ]);
      await db.close();
    });
  });
}
