import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/constants/arupadai.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Arupadai abode names resolve against the bundled database', () {
    // This is the critical guard the task brief calls out: a typo in any
    // of the six Tamil strings in lib/constants/arupadai.dart would not
    // throw -- it would silently produce a permanently 0/N panel, because
    // `songs.place` / `temples.name` lookups simply return nothing. This
    // test opens the real bundled asset database (not a hand-built
    // fixture) so a typo against the actual shipped data is caught.
    test(
      'each of the six Tamil names has a temples row with the expected song_count',
      () async {
        final assetPath = p.join(
          Directory.current.path,
          'assets',
          'thiruppugazh.db',
        );
        expect(
          File(assetPath).existsSync(),
          isTrue,
          reason: 'bundled asset db not found at $assetPath',
        );

        final db = await databaseFactory.openDatabase(
          assetPath,
          options: OpenDatabaseOptions(readOnly: true),
        );

        try {
          for (final abode in Arupadai.abodes) {
            final rows = await db.query(
              'temples',
              columns: ['name', 'song_count'],
              where: 'name = ?',
              whereArgs: [abode.tamilName],
            );
            expect(
              rows,
              hasLength(1),
              reason:
                  'temples table has no row named "${abode.tamilName}" '
                  '(romanized: ${abode.romanizedName})',
            );
            expect(
              rows.first['song_count'],
              abode.songCount,
              reason:
                  'song_count mismatch for "${abode.tamilName}" '
                  '(romanized: ${abode.romanizedName})',
            );
          }
        } finally {
          await db.close();
        }
      },
    );

    test('the six expected counts sum to Arupadai.totalSongCount', () {
      final sum = Arupadai.abodes.fold<int>(
        0,
        (total, abode) => total + abode.songCount,
      );
      expect(sum, Arupadai.totalSongCount);
    });

    test('songs.place has rows matching each Tamil abode name', () async {
      final assetPath = p.join(
        Directory.current.path,
        'assets',
        'thiruppugazh.db',
      );
      final db = await databaseFactory.openDatabase(
        assetPath,
        options: OpenDatabaseOptions(readOnly: true),
      );

      try {
        for (final abode in Arupadai.abodes) {
          final result = await db.rawQuery(
            'SELECT COUNT(*) as count FROM songs WHERE place = ?',
            [abode.tamilName],
          );
          final count = result.first['count'] as int;
          expect(
            count,
            abode.songCount,
            reason:
                'songs.place count mismatch for "${abode.tamilName}" '
                '(romanized: ${abode.romanizedName})',
          );
        }
      } finally {
        await db.close();
      }
    });
  });

  group('DatabaseHelper.getArupadaiProgress', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync(
        'thiruppugazh_arupadai_test_',
      );
    });

    tearDown(() async {
      DatabaseHelper().resetDatabaseForTesting();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Best-effort cleanup; a lingering open handle on some platforms
        // shouldn't fail the test.
      }
    });

    test(
      'returns a completed count per abode, defaulting to 0 when unvisited',
      () async {
        final path = p.join(tempDir.path, 'progress.db');
        final db = await DatabaseHelper().openDatabaseAtPathForTesting(path);
        DatabaseHelper().setDatabaseForTesting(db);

        final parangkundram = Arupadai.abodes[0].tamilName;
        final palani = Arupadai.abodes[2].tamilName;

        await db.insert('songs', {
          'id': 1,
          'title': 'Song 1',
          'place': parangkundram,
        });
        await db.insert('songs', {
          'id': 2,
          'title': 'Song 2',
          'place': parangkundram,
        });
        await db.insert('songs', {'id': 3, 'title': 'Song 3', 'place': palani});
        // A song at a place outside the six abodes should not leak in.
        await db.insert('songs', {
          'id': 4,
          'title': 'Song 4',
          'place': 'ஒரு ஊர்',
        });

        await db.insert('reading_log', {
          'song_id': 1,
          'read_on': '2026-09-22',
          'dwell_seconds': 90,
          'completed': 1,
        });
        await db.insert('reading_log', {
          'song_id': 2,
          'read_on': '2026-09-22',
          'dwell_seconds': 90,
          'completed': 1,
        });
        await db.insert('reading_log', {
          'song_id': 3,
          'read_on': '2026-09-22',
          'dwell_seconds': 10,
          'completed': 0,
        });
        await db.insert('reading_log', {
          'song_id': 4,
          'read_on': '2026-09-22',
          'dwell_seconds': 90,
          'completed': 1,
        });

        final progress = await DatabaseHelper().getArupadaiProgress();

        expect(progress.length, Arupadai.abodes.length);
        expect(progress[parangkundram], 2);
        expect(progress[palani], 0);
        for (final abode in Arupadai.abodes.skip(3)) {
          expect(progress[abode.tamilName], 0);
        }

        await db.close();
      },
    );
  });
}
