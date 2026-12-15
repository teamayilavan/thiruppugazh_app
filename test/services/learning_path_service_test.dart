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
        return '{"levels": [[1, 2], [3]]}';
      },
    );
    expect(await service.levels(), [
      [1, 2],
      [3],
    ]);
    await service.levels();
    expect(loads, 1);
  });

  test('a failed read is tried again next time', () async {
    var fail = true;
    final service = LearningPathService(
      load: () async {
        if (fail) throw StateError('no asset');
        return '{"levels": [[1]]}';
      },
    );
    await expectLater(service.levels(), throwsStateError);
    fail = false;
    expect(await service.levels(), [
      [1],
    ]);
  });

  group('the bundled levels (assets/learning_path.json)', () {
    late List<List<int>> levels;
    late Database db;

    setUpAll(() async {
      final map =
          jsonDecode(File('assets/learning_path.json').readAsStringSync())
              as Map<String, dynamic>;
      levels = [
        for (final l in map['levels'] as List)
          [for (final i in l as List) i as int],
      ];
      db = await databaseFactoryFfi.openDatabase(
        File('assets/thiruppugazh.db').absolute.path,
        options: OpenDatabaseOptions(readOnly: true),
      );
    });
    tearDownAll(() => db.close());

    test('are 12 levels of 8 to 11 songs, 110 in all, none twice', () {
      expect(levels, hasLength(12));
      for (final level in levels) {
        expect(level.length, inInclusiveRange(8, 11));
      }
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

    test('begin with the 4-line songs, then 8-line songs', () async {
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
      for (final id in levels.first) {
        expect(await lines(id), 4);
      }
      for (final id in levels.skip(1).expand((l) => l)) {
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
