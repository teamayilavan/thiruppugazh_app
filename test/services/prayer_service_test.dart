import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/prayer_model.dart';
import 'package:thiruppugazh/services/daily_song_service.dart';
import 'package:thiruppugazh/services/prayer_service.dart';

import '../support/fake_prayers.dart';

void main() {
  test('reads the prayers once', () async {
    var reads = 0;
    final service = PrayerService(
      load: () async {
        reads++;
        return testPrayersJson;
      },
    );
    final first = await service.prayers();
    await service.prayers();
    expect(reads, 1);
    expect(first.map((p) => p.key), ['1', '2']);
    expect(first.first.lines, ['first alpha line', 'grant me alpha']);
    expect(first.first.songId, 1);
  });

  test('a failed read is tried again', () async {
    var reads = 0;
    final service = PrayerService(
      load: () async => ++reads == 1 ? 'not json' : testPrayersJson,
    );
    await expectLater(service.prayers(), throwsFormatException);
    expect(await service.prayers(), hasLength(2));
  });

  test("today's prayer is the same all day and picked apart from the song", () {
    final days = [for (var d = 0; d < 60; d++) DateTime(2027, 1, 1 + d)];
    final prayers = [for (final d in days) dailyPrayerIndexForDate(d, 425)];
    expect(
      dailyPrayerIndexForDate(DateTime(2027, 1, 1, 23, 59), 425),
      prayers[0],
    );
    expect(prayers, everyElement(inInclusiveRange(0, 424)));
    expect(
      prayers,
      isNot([for (final d in days) dailySongIndexForDate(d, 425)]),
    );
  });

  test('the bundled prayers are complete', () async {
    final prayers = await PrayerService(
      load: () => File('assets/prayers.json').readAsString(),
    ).prayers();
    expect(prayers, hasLength(425));
    expect(prayers.map((p) => p.key).toSet(), hasLength(425));
    for (final Prayer p in prayers) {
      expect(p.lines, isNotEmpty, reason: p.key);
      expect(p.title, isNotEmpty, reason: p.key);
      expect(p.lines.join(' '), contains(p.word), reason: p.key);
      expect(
        '${p.place}${p.meaning}',
        isNot(matches(RegExp('[*\r\n\u00a0]'))),
        reason: p.key,
      );
      // Letters once missing at the source (scripts/song_data_v8.py).
      expect(
        ' ${p.meaning}',
        isNot(matches(RegExp(r'[ (](ஹஸ்ரார|த்வம்)|\( ?\+|ராஜ [,ம]|ஆதிே'))),
        reason: p.key,
      );
      expect(p.firstVerse, inInclusiveRange(0, p.lastVerse), reason: p.key);
    }
    // The master copy and the bundled data must not drift apart.
    final master =
        jsonDecode(
              File('scriptures/prayers/prayers_v2.json').readAsStringSync(),
            )
            as List;
    expect(prayers.map((p) => p.key), [
      for (final m in master)
        if (m['key'] != '1329' && m['key'] != '1337') m['key'],
    ]);
  });
}
