import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/services/daily_song_service.dart';
import 'package:thiruppugazh/services/prayer_service.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/today_card.dart';

import '../../support/fake_prayers.dart';
import '../../support/fake_song_repo.dart';

void main() {
  // Two days running with different songs.
  var day = DateTime(2026, 12, 26, 22);
  String titleOn(DateTime d) =>
      testSongs[dailySongIndexForDate(d, testSongs.length)].title;
  while (titleOn(day) == titleOn(day.add(const Duration(days: 1)))) {
    day = day.add(const Duration(days: 1));
  }
  final next = day.add(const Duration(days: 1));
  late DateTime now;

  Future<void> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    now = day;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SongRepository>.value(value: FakeSongRepo()),
          Provider<PrayerService>.value(value: fakePrayerService()),
          ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
        ],
        child: MaterialApp(
          theme: lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: TodayCard(now: () => now)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(titleOn(day)), findsOneWidget);
  }

  testWidgets('a new day while the app was away shows the new song', (
    tester,
  ) async {
    await open(tester);
    now = next;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(titleOn(next)), findsOneWidget);
    expect(find.text(titleOn(day)), findsNothing);
  });

  testWidgets('so does midnight with the app open', (tester) async {
    await open(tester);
    now = DateTime(next.year, next.month, next.day, 0, 0, 2);
    await tester.pump(const Duration(hours: 2, seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(titleOn(next)), findsOneWidget);
  });

  testWidgets('TalkBack reads each card once', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(TodayCard)))!;
    for (final (key, label) in [
      ('home_todays_song', l10n.todaysSong),
      ('home_todays_prayer', l10n.todaysPrayer),
    ]) {
      final node = tester.getSemantics(find.byKey(ValueKey(key)));
      expect(label.allMatches(node.label), hasLength(1));
      expect(node.label, isNot(contains('\n')));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }
    semantics.dispose();
  });
}
