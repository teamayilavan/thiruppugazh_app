import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/models/highlight_model.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/repositories/learning_store.dart';
import 'package:thiruppugazh/services/backup_service.dart';
import 'package:thiruppugazh/utils/highlight_lines.dart';

import '../support/test_db.dart';

/// The bundled database of 1.9.0, before v8 corrected the song text.
const _v6Commit = '0c75b2a';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final helper = DatabaseHelper();

  test(
    'English highlights from 1.9.0 stay on their lines, and links stay',
    () async {
      final r = await Process.run('git', [
        'show',
        '$_v6Commit:assets/thiruppugazh.db',
      ], stdoutEncoding: null);
      if (r.exitCode != 0) {
        markTestSkipped('git history for $_v6Commit not available');
        return;
      }
      final dir = Directory.systemTemp.createTempSync('marks');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/thiruppugazh.db';
      File(path).writeAsBytesSync(r.stdout as List<int>);
      await databaseFactoryFfi.setDatabasesPath(dir.path);
      DatabaseHelper.resetForTesting();
      addTearDown(DatabaseHelper.resetForTesting);

      final old = await databaseFactoryFfi.openDatabase(path);
      await helper.migrateToV6(old);
      await old.insert('links', {
        'song_id': 311,
        'url': 'https://example.org/a',
        'title': 'a',
        'created_at': '2026-01-01T00:00:00.000',
      });
      final links = await old.query('links');
      await old.execute('PRAGMA user_version = 6');
      await old.close();
      // Line 5 of song 311 began with three tune lines in 1.9.0.
      const text = 'chiRaithiraN dokkath thokkavi naippan ...... thavikAram';

      final db = await helper.database;
      addTearDown(db.close);
      expect(await db.query('links'), links);
      final song = (await helper.getSongsByIds([311])).single;
      final moved = song.englishLyricsList.indexWhere((l) => l.trim() == text);
      expect(moved, 2);
      await helper.addHighlight(
        Highlight(
          songId: 311,
          verseIndex: moved + 3,
          textContent: text,
          createdAt: DateTime(2026),
        ),
      );
      final mark = (await helper.getHighlightsForSong(311)).single;
      expect(
        highlightLine(mark, song.englishLyricsList, song.lyricsList),
        moved,
      );
    },
  );

  group('importing highlights', () {
    Highlight mark(int line, String text) => Highlight(
      songId: 1,
      verseIndex: line,
      textContent: text,
      createdAt: DateTime(2027),
    );

    Future<List<(int, String)>> marks() async => [
      for (final h in await helper.getHighlightsForSong(1))
        (h.verseIndex, h.textContent),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    Map<String, dynamic> backup(List<Highlight> list) => {
      'version': 1,
      'favorites': <int>[],
      'categories': <Object>[],
      'highlights': [for (final h in list) h.toMap()],
    };

    Future<void> open() async {
      final db = await openTestDatabase();
      await db.update('songs', {
        'lyrics_list': '["a","b","c","d","e","f"]',
      }, where: 'id = 1');
    }

    test('two marks that share a line number are both kept', () async {
      await open();
      // 'c' was line 5 before a correction; 'f' is line 5 now.
      await helper.addHighlight(mark(5, 'c'));
      await helper.addHighlight(mark(5, 'f'));
      final saved = await BackupService().buildBackupJson();
      await BackupService().applyImport(saved);
      await BackupService().applyImport(saved);
      expect(await marks(), unorderedEquals([(5, 'c'), (5, 'f')]));
    });

    test('an old mark takes the place of the one on the same line', () async {
      await open();
      await helper.addHighlight(mark(2, 'c'));
      await BackupService().applyImport(backup([mark(5, 'c')]));
      expect(await marks(), [(5, 'c')]);
    });
  });

  test('a recitation that cannot be saved leaves its verses alone', () async {
    final db = await openTestDatabase();
    final store = SqliteLearningStore();
    await store.addSong(LearningSong(songId: 1, addedAt: DateTime(2027)));
    VerseProgress verse(int box) => VerseProgress(
      songId: 1,
      verseIndex: 0,
      verseHash: 'f1:00000000',
      box: box,
      dueOn: '2027-01-20',
      introducedAt: DateTime(2027),
    );
    await store.saveVerse(verse(6));
    await db.execute('DROP TABLE song_recitations');
    await expectLater(
      store.saveRecitation(
        const SongRecitation(songId: 1, box: 3, dueOn: '2027-01-20'),
        verses: [verse(3)],
      ),
      throwsA(isA<DatabaseException>()),
    );
    expect((await store.progress()).single.box, 6);
  });
}
