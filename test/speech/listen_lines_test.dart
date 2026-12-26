import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/speech/listen_lines.dart';
import 'package:thiruppugazh/speech/spoken_line.dart';

/// Every song in the bundled database that can be read aloud.
void main() {
  test('English lines match what is read, for nearly every song', () async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(
      File('assets/thiruppugazh.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    final songs = [for (final r in await db.query('songs')) Song.fromMap(r)];
    await db.close();

    final without = <int>[];
    var lines = 0;
    var unmarked = 0;
    for (final song in songs) {
      final tamil = song.mayuragiriLyricsSeparatedList;
      if (tamil.isEmpty) continue;
      final english = englishListenLines(song);
      if (english == null) {
        without.add(song.id);
        continue;
      }
      for (var i = 0; i < tamil.length; i++) {
        final line = SpokenLine.parse(tamil[i], english: english[i]);
        if (!line.isSpoken) continue;
        lines++;
        final starts = [
          ...line
              .wordStarts(List.filled(line.phones.length, 5))
              .whereType<int>(),
        ];
        if (starts.isEmpty) unmarked++;
        expect(starts, [...starts]..sort(), reason: '${song.id}: $i');
      }
    }
    printOnFailure('$lines lines, $unmarked unmarked; without: $without');
    expect(without.length, lessThanOrEqualTo(38), reason: '$without');
    expect(unmarked, 0);
  });
}
