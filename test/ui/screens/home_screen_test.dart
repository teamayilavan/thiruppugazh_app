import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/reading_state_provider.dart';
import 'package:thiruppugazh/ui/screens/chanting_screen.dart';
import 'package:thiruppugazh/ui/widgets/discover_card.dart';
import 'package:thiruppugazh/ui/widgets/today_card.dart';
import 'package:thiruppugazh/ui/screens/home_screen.dart';
import 'package:thiruppugazh/ui/screens/search_screen.dart';

import '../../support/fake_song_repo.dart';
import '../../support/shell_harness.dart';

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;

/// Charlie Song (id 3) is a favorite.
class _FavoritesRepo extends FakeSongRepo {
  @override
  Future<List<Song>> getFavoriteSongs() async =>
      testSongs.where((s) => s.id == 3).toList();
}

void main() {
  testWidgets('no floating buttons; search is a field that opens Search', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    expect(
      find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(FloatingActionButton),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('home_search_field')));
    await settleShell(tester);
    expect(find.byType(SearchScreen), findsOneWidget);
    // Tapping a search box means "I want to type": the cursor is in the
    // field without a second tap.
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byType(SearchScreen),
        matching: find.byType(TextField),
      ),
    );
    expect(field.focusNode!.hasFocus, isTrue);
  });

  for (final language in const ['en', 'ta']) {
    testWidgets('the four buttons make two rows of two, $language', (
      tester,
    ) async {
      await pumpShell(tester, phonePortrait, language: language);
      final buttons = [
        find.byKey(const ValueKey('home_favorites')),
        find.byKey(const ValueKey('home_temples')),
        find.byKey(const ValueKey('home_random')),
        find.byKey(const ValueKey('home_recent')),
      ];
      final rects = [for (final b in buttons) tester.getRect(b)];
      expect(rects[1].top, rects[0].top, reason: 'first row');
      expect(rects[3].top, rects[2].top, reason: 'second row');
      expect(rects[2].top, greaterThan(rects[0].bottom));
      for (final r in rects) {
        expect(
          r.width,
          moreOrLessEquals(rects.first.width),
          reason: 'same width',
        );
        // Wider than tall, and a comfortable tap target.
        expect(r.width, greaterThan(r.height));
        expect(r.height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('recent lists the last opened songs, newest first', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    final reading = Provider.of<ReadingStateProvider>(
      tester.element(find.byType(HomeScreen)),
      listen: false,
    );
    await tester.runAsync(() async {
      await reading.recordOpened(2);
      await reading.recordOpened(5);
    });
    await tester.ensureVisible(find.byKey(const ValueKey('home_recent')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('home_recent')));
    await settleShell(tester);

    final l10n = _l10n(tester);
    expect(find.text(l10n.recentlyRead), findsOneWidget);
    final sheet = find.byType(BottomSheet);
    final echo = find.descendant(of: sheet, matching: find.text('Echo Song'));
    final bravo = find.descendant(of: sheet, matching: find.text('Bravo Song'));
    expect(echo, findsOneWidget);
    expect(bravo, findsOneWidget);
    expect(tester.getTopLeft(echo).dy, lessThan(tester.getTopLeft(bravo).dy));
  });

  testWidgets('recent explains itself before any song is opened', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    await tester.ensureVisible(find.byKey(const ValueKey('home_recent')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('home_recent')));
    await settleShell(tester);
    expect(find.text(_l10n(tester).recentEmpty), findsOneWidget);
  });

  testWidgets('favorite songs carry a small heart in the list', (tester) async {
    await pumpShell(tester, tabletPortrait, repo: _FavoritesRepo());
    await settleShell(tester);
    final list = find.byType(HomeScreen);
    // Scoped to the list rows: Today's song card can show the same title,
    // depending on the date.
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, 'Echo Song'),
      200,
      scrollable: find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first,
    );
    final hearts = find.descendant(
      of: list,
      matching: find.byIcon(Icons.favorite),
    );
    expect(hearts, findsOneWidget);
    final charlieRow = find.widgetWithText(ListTile, 'Charlie Song');
    expect(
      find.descendant(of: charlieRow, matching: find.byIcon(Icons.favorite)),
      findsOneWidget,
    );
  });

  testWidgets('the all songs heading shows the count', (tester) async {
    await pumpShell(tester, tabletPortrait);
    final l10n = _l10n(tester);
    await tester.scrollUntilVisible(
      find.text(l10n.allSongsCount(testSongs.length)),
      200,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text(l10n.allSongsCount(testSongs.length)), findsOneWidget);
  });

  testWidgets("order: Discover, search, Today's song, then the buttons", (
    tester,
  ) async {
    await pumpShell(tester, tabletPortrait, showDiscoverCard: true);
    double top(Finder f) => tester.getTopLeft(f).dy;
    final discover = find.byType(DiscoverCard);
    final search = find.byKey(const ValueKey('home_search_field'));
    final buttons = find.byKey(const ValueKey('home_favorites'));
    final today = find.byType(TodayCard);
    expect(discover, findsOneWidget);
    expect(top(discover), lessThan(top(search)));
    expect(top(search), lessThan(top(buttons)));
    if (today.evaluate().isNotEmpty) {
      expect(top(search), lessThan(top(today)));
      expect(top(today), lessThan(top(buttons)));
    }
    expect(find.text(_l10n(tester).continueWhereLeftOff), findsNothing);
  });

  testWidgets('recent offers to resume chanting where it stopped', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    final reading = Provider.of<ReadingStateProvider>(
      tester.element(find.byType(HomeScreen)),
      listen: false,
    );
    await tester.runAsync(() async {
      await reading.recordOpened(2);
      await reading.recordChantPosition(5, 0);
    });
    await tester.ensureVisible(find.byKey(const ValueKey('home_recent')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('home_recent')));
    await settleShell(tester);

    // Only the song with a saved verse has the resume button.
    expect(find.byKey(const ValueKey('recent_resume_5')), findsOneWidget);
    expect(find.byKey(const ValueKey('recent_resume_2')), findsNothing);
    expect(find.textContaining('Chanting: 1 of'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recent_resume_5')));
    await settleShell(tester);
    final chanting = tester.widget<ChantingScreen>(find.byType(ChantingScreen));
    expect(chanting.song.id, 5);
    expect(chanting.initialIndex, 0);
  });
}
