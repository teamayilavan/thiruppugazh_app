import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/services/learning_path_service.dart';
import 'package:thiruppugazh/utils/learning_verses.dart';

void main() {
  sqfliteFfiInit();

  test('reads the levels and keeps them after the first read', () async {
    var loads = 0;
    final service = LearningPathService(
      load: () async {
        loads++;
        return '{"levels": ['
            '{"group": "pothu", "part": 1, "songs": [1, 2]},'
            '{"group": "pothu", "part": 2, "songs": [3]}]}';
      },
    );
    final levels = await service.levels();
    expect(levelSongs(levels), [
      [1, 2],
      [3],
    ]);
    expect(levels.map((l) => (l.group, l.part, l.parts)), [
      (PathGroup.pothu, 1, 2),
      (PathGroup.pothu, 2, 2),
    ]);
    await service.levels();
    expect(loads, 1);
  });

  test('a failed read is tried again next time', () async {
    var fail = true;
    final service = LearningPathService(
      load: () async {
        if (fail) throw StateError('no asset');
        return '{"levels": [{"group": "pothu", "part": 1, "songs": [1]}]}';
      },
    );
    await expectLater(service.levels(), throwsStateError);
    fail = false;
    expect(levelSongs(await service.levels()), [
      [1],
    ]);
  });

  group('the bundled levels (assets/learning_path.json)', () {
    late List<PathLevel> named;
    late List<List<int>> levels;
    late Database db;

    setUpAll(() async {
      named = await LearningPathService(
        load: () async => File('assets/learning_path.json').readAsStringSync(),
      ).levels();
      levels = levelSongs(named);
      db = await databaseFactoryFfi.openDatabase(
        File('assets/thiruppugazh.db').absolute.path,
        options: OpenDatabaseOptions(readOnly: true),
      );
    });
    tearDownAll(() => db.close());

    test('are 14 levels of at most 10 songs, 110 in all, none twice', () {
      expect(named.map((l) => (l.group, l.songs.length)), [
        (PathGroup.vinayagar, 1),
        (PathGroup.fourLines, 8),
        (PathGroup.arupadai, 9),
        (PathGroup.arupadai, 9),
        (PathGroup.panchaBootha, 6),
        (PathGroup.panchaBootha, 6),
        (PathGroup.sthalam, 10),
        (PathGroup.sthalam, 9),
        (PathGroup.sthalam, 9),
        (PathGroup.sthalam, 9),
        (PathGroup.pothu, 9),
        (PathGroup.pothu, 9),
        (PathGroup.pothu, 8),
        (PathGroup.pothu, 8),
      ]);
      final all = levels.expand((l) => l).toList();
      expect(all, hasLength(110));
      expect(all.toSet(), hasLength(110));
    });

    test('hold every song of 8 lines or fewer, and no other', () async {
      final rows = await db.rawQuery('SELECT id, lyrics_list FROM songs');
      final short = {
        for (final r in rows)
          if ((jsonDecode(r['lyrics_list'] as String) as List).length <= 8)
            r['id'] as int,
      }..removeAll(learningBlocklist);
      expect(levels.expand((l) => l).toSet(), short);
    });

    test('begin with Vinayagar, then the 4-line songs, then 8 lines', () async {
      Future<int> lines(int id) async =>
          (jsonDecode(
                    (await db.query(
                          'songs',
                          columns: ['lyrics_list'],
                          where: 'id = ?',
                          whereArgs: [id],
                        )).single['lyrics_list']
                        as String,
                  )
                  as List)
              .length;
      expect(levels.first, [3]);
      for (final id in levels[1]) {
        expect(await lines(id), 4);
      }
      for (final id in levels.skip(2).expand((l) => l)) {
        expect(await lines(id), 8);
      }
    });

    test('include the songs with a known weak spot, to fix later', () {
      final all = levels.expand((l) => l).toSet();
      expect(
        all,
        containsAll([3, 107, 1247, 1304, 1328, 1329, 1330, 1332, 1333, 1337]),
      );
    });
  });
}
