import 'dart:convert';

import 'package:thiruppugazh/services/prayer_service.dart';

/// Two prayers from [testSongs], whose lyrics are 'line one', 'line two'.
final String testPrayersJson = jsonEncode([
  for (final (song, word) in [(1, 'alpha'), (2, 'bravo')])
    {
      'key': '$song',
      'song': song,
      'title': 'Prayer title $song',
      'place': 'Place $song',
      'lines': ['first $word line', 'grant me $word'],
      'word': word,
      'meaning': 'meaning of $word',
      'first_verse': 0,
      'last_verse': 0,
    },
]);

PrayerService fakePrayerService([String? json]) =>
    PrayerService(load: () async => json ?? testPrayersJson);
