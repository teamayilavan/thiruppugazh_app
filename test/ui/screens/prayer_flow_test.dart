import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/services/daily_song_service.dart';
import 'package:thiruppugazh/ui/screens/prayer_screen.dart';
import 'package:thiruppugazh/ui/screens/prayers_screen.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';
import 'package:thiruppugazh/ui/widgets/prayer_card.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_prayers.dart';
import '../../support/shell_harness.dart';

/// 0 or 1: which of the two test prayers is today's.
int get _today => dailyPrayerIndexForDate(DateTime.now(), 2);
String get _todaysWord => ['alpha', 'bravo'][_today];

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settleShell(tester);
}

Future<void> _openAll(WidgetTester tester) async {
  await _tap(tester, find.text(_l10n(tester).learn));
  await _tap(tester, find.byKey(const ValueKey('learn_all_prayers')));
}

/// Text inside lines drawn as rich text, where the asking word is its own span.
Finder _line(String text) => find.textContaining(text, findRichText: true);

void main() {
  testWidgets("Home shows today's prayer and it opens its page", (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    expect(find.text(_l10n(tester).todaysPrayer), findsOneWidget);
    expect(find.text(_l10n(tester).todaysSong), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));

    expect(find.byType(PrayerScreen), findsOneWidget);
    expect(_line('grant me $_todaysWord'), findsOneWidget);
    expect(find.text('meaning of $_todaysWord'), findsOneWidget);
  });

  testWidgets("today's prayer and today's song are two cards", (tester) async {
    await pumpShell(tester, phonePortrait);
    Finder cardOf(String key) => find.ancestor(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(Card),
    );
    final prayerCard = cardOf('home_todays_prayer');
    final songCard = cardOf('home_todays_song');
    expect(prayerCard, findsOneWidget);
    expect(songCard, findsOneWidget);
    expect(tester.widget(prayerCard), isNot(same(tester.widget(songCard))));
    // The prayer first, then the song, with a gap between them.
    expect(
      tester.getTopLeft(songCard).dy,
      greaterThan(tester.getBottomLeft(prayerCard).dy),
    );
  });

  testWidgets('Home still shows the song if the prayers cannot be read', (
    tester,
  ) async {
    await pumpShell(
      tester,
      phonePortrait,
      prayers: fakePrayerService('broken'),
    );
    expect(find.text(_l10n(tester).todaysSong), findsOneWidget);
    expect(find.text(_l10n(tester).todaysPrayer), findsNothing);
  });

  testWidgets('the Learn tab leads to every prayer', (tester) async {
    await pumpShell(tester, phonePortrait);
    await _openAll(tester);

    expect(find.byType(PrayersScreen), findsOneWidget);
    expect(_line('first alpha line'), findsOneWidget);
    expect(_line('first bravo line'), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('prayer_row_2')));
    expect(find.byType(PrayerScreen), findsOneWidget);
    expect(_line('grant me bravo'), findsOneWidget);
  });

  testWidgets('the feed shows whole prayers', (tester) async {
    await pumpShell(tester, phonePortrait);
    await _openAll(tester);
    await _tap(tester, find.text(_l10n(tester).prayersFeed));

    expect(find.byType(PrayerCard), findsNWidgets(2));
    expect(find.text('meaning of alpha'), findsOneWidget);
    expect(find.text('meaning of bravo'), findsOneWidget);
  });

  testWidgets('a prayer opens its song', (tester) async {
    await pumpShell(tester, phonePortrait);
    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));
    await _tap(tester, find.text(_l10n(tester).learnOpenSong));
    expect(find.byType(SongDetailScreen), findsOneWidget);
  });

  testWidgets("a prayer's verses are added to learning", (tester) async {
    final store = FakeLearningStore();
    await pumpShell(tester, phonePortrait, learningStore: store);
    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));
    await _tap(tester, find.text(_l10n(tester).prayerLearn));

    expect(store.learning.keys, [_today + 1]);
    expect(store.learning[_today + 1]!.lastVerse, isNull);
    expect(find.text(_l10n(tester).prayerInLearning), findsOneWidget);
    expect(find.text(_l10n(tester).learnAdded), findsOneWidget);
  });

  testWidgets('long Tamil prayers fit a small phone, list and feed', (
    tester,
  ) async {
    final json = jsonEncode([
      for (final song in [1, 2])
        {
          'key': '$song',
          'song': song,
          'title': 'கருவடைந்து பத்துற்ற திங்கள் வயிறிருந்து',
          'place': 'திருப்பரங்குன்றம்',
          'lines': [
            'திகழ் புகழ் கற்றுச் சொற்கள் பயிற்றித் திருவடியைப் பற்றித்',
            'செனனம் அறுக்கைக்குப் பர முத்திக்கு அருள்தாராய்',
          ],
          'word': 'அருள்தாராய்',
          'meaning': 'பிறவி அறுபடுவதற்கு மேலான முக்தியை அருள்வாயாக',
          'first_verse': 0,
          'last_verse': 0,
        },
    ]);
    await pumpShell(
      tester,
      const Size(320, 640),
      language: 'ta',
      prayers: fakePrayerService(json),
    );
    expect(tester.takeException(), isNull);
    await _openAll(tester);
    await _tap(tester, find.text(_l10n(tester).prayersFeed));
    expect(find.byType(PrayerCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
