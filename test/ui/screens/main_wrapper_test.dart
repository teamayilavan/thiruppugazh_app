import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/reading_state_provider.dart';
import 'package:thiruppugazh/services/daily_song_service.dart';
import 'package:thiruppugazh/services/reminder_notification_service.dart';
import 'package:thiruppugazh/ui/screens/home_screen.dart';
import 'package:thiruppugazh/ui/screens/learning_session_screen.dart';
import 'package:thiruppugazh/ui/screens/discover_screen.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/song_list_screen.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';
import 'package:thiruppugazh/ui/widgets/raised_tile.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/shell_harness.dart';

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(MainWrapper)))!;

Finder _readerHint(WidgetTester tester) =>
    find.text(_l10n(tester).selectSongToRead);

/// The reading pane's labelled Previous song / Next song buttons.
Finder _labelledButton(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is TextButton),
);

Finder _nextButton(WidgetTester tester) =>
    _labelledButton(_l10n(tester).nextSong);

Finder _prevButton(WidgetTester tester) =>
    _labelledButton(_l10n(tester).previousSong);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;

Future<void> _openFromList(WidgetTester tester, String title) async {
  // The list sits below the search field and buttons; bring the row into
  // view first. Only list rows: on some dates Today's song card shows the
  // same title.
  final row = find.widgetWithText(ListTile, title);
  await tester.scrollUntilVisible(
    row,
    200,
    scrollable: find
        .descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(row);
  await settleShell(tester);
}

/// The title the reader shows (the song page's heading).
Finder _heading(String title) => find.descendant(
  of: find.byType(SongDetailScreen),
  matching: find.text(title),
);

void main() {
  group('navigation by window size', () {
    testWidgets('a phone held upright keeps the bottom bar', (tester) async {
      await pumpShell(tester, phonePortrait);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(_readerHint(tester), findsNothing);
    });

    testWidgets('a phone held sideways gets a rail but no reading pane', (
      tester,
    ) async {
      await pumpShell(tester, phoneLandscape);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(_readerHint(tester), findsNothing);
    });

    testWidgets('a tablet in portrait gets a rail but no reading pane', (
      tester,
    ) async {
      await pumpShell(tester, tabletPortrait);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(_readerHint(tester), findsNothing);
    });

    testWidgets('a tablet in landscape shows the list and an empty reader', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(_readerHint(tester), findsOneWidget);
      // The list starts below the Today card on a window this short.
      await tester.scrollUntilVisible(
        find.text('Alpha Song'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Alpha Song'), findsWidgets);
    });
  });

  group('reading pane', () {
    testWidgets('starts with the song read last time', (tester) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 3);
      expect(_readerHint(tester), findsNothing);
      expect(_heading('Charlie Song'), findsOneWidget);
      // Neighbours are 2 and 5 (there is no 4).
      expect(_enabled(tester, _prevButton(tester)), isTrue);
      expect(_enabled(tester, _nextButton(tester)), isTrue);
    });

    testWidgets('previous, chanting and next share the song page bar', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 3);
      final songBar = find.descendant(
        of: find.byType(SongDetailScreen),
        matching: find.byType(AppBar),
      );
      // One bar above the song, not a second strip of arrows.
      expect(songBar, findsOneWidget);
      for (final control in [
        _prevButton(tester),
        _nextButton(tester),
        find.byTooltip(_l10n(tester).chantingMode),
      ]) {
        expect(find.descendant(of: songBar, matching: control), findsOneWidget);
      }
    });

    testWidgets('the title joins the pane bar once the song scrolls', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 3);
      final songBar = find.descendant(
        of: find.byType(SongDetailScreen),
        matching: find.byType(AppBar),
      );
      Finder barTitle() =>
          find.descendant(of: songBar, matching: find.text('Charlie Song'));
      expect(barTitle(), findsNothing);

      await tester.drag(
        find
            .descendant(
              of: find.byType(SongDetailScreen),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -400),
      );
      await settleShell(tester);
      expect(barTitle(), findsOneWidget);
    });

    testWidgets('showing the remembered song does not count as opening it', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 3);
      final reading = Provider.of<ReadingStateProvider>(
        tester.element(find.byType(MainWrapper)),
        listen: false,
      );
      // Still the same single entry: restoring didn't touch the history.
      expect(reading.recentSongIds, [3]);
    });

    testWidgets('a remembered song that no longer exists leaves it empty', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 999);
      expect(_readerHint(tester), findsOneWidget);
    });

    testWidgets('tapping a song opens it; next and previous move by number', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape);
      await _openFromList(tester, 'Charlie Song');
      expect(_heading('Charlie Song'), findsOneWidget);

      await tester.tap(_nextButton(tester));
      await settleShell(tester);
      expect(_heading('Echo Song'), findsOneWidget);

      await tester.tap(_prevButton(tester));
      await settleShell(tester);
      expect(_heading('Charlie Song'), findsOneWidget);
    });

    testWidgets('previous is disabled at the first song', (tester) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 1);
      expect(_heading('Alpha Song'), findsOneWidget);
      expect(_enabled(tester, _prevButton(tester)), isFalse);
      expect(_enabled(tester, _nextButton(tester)), isTrue);
    });

    testWidgets('next is disabled at the last song', (tester) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 6);
      expect(_heading('Foxtrot Song'), findsOneWidget);
      expect(_enabled(tester, _nextButton(tester)), isFalse);
      expect(_enabled(tester, _prevButton(tester)), isTrue);
    });

    testWidgets('the arrow keys move through the songs', (tester) async {
      await pumpShell(tester, tabletLandscape);
      await _openFromList(tester, 'Bravo Song');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settleShell(tester);
      expect(_heading('Charlie Song'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settleShell(tester);
      expect(_heading('Bravo Song'), findsOneWidget);
    });

    testWidgets('the arrow keys do nothing at the end of the list', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 6);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settleShell(tester);
      expect(_heading('Foxtrot Song'), findsOneWidget);
    });

    testWidgets('the arrow keys leave a search box alone', (tester) async {
      await pumpShell(tester, tabletLandscape);
      await _openFromList(tester, 'Bravo Song');

      // Ctrl+F opens search with its text field focused.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settleShell(tester);
      expect(find.byType(TextField), findsOneWidget);
      await tester.tap(find.byType(TextField));
      await settleShell(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settleShell(tester);
      expect(_heading('Bravo Song'), findsOneWidget);
      expect(_heading('Charlie Song'), findsNothing);
    });
  });

  group('rotating a tablet', () {
    testWidgets('a song open in the pane becomes a full page in portrait', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape);
      await _openFromList(tester, 'Charlie Song');
      expect(find.byType(SongDetailScreen), findsOneWidget);

      tester.view.physicalSize = tabletPortrait;
      await settleShell(tester);

      // The song is still on screen, now as a page on top of the tab, and the
      // pane's previous/next bar is gone.
      expect(find.byType(SongDetailScreen), findsOneWidget);
      expect(_heading('Charlie Song'), findsOneWidget);
      expect(_nextButton(tester), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('a full page folds back into the pane in landscape', (
      tester,
    ) async {
      await pumpShell(tester, tabletPortrait);
      await _openFromList(tester, 'Charlie Song');
      expect(find.byType(SongDetailScreen), findsOneWidget);
      expect(_nextButton(tester), findsNothing);

      tester.view.physicalSize = tabletLandscape;
      await settleShell(tester);

      // Exactly one song page, now inside the pane (it has the bar).
      expect(find.byType(SongDetailScreen), findsOneWidget);
      expect(_heading('Charlie Song'), findsOneWidget);
      expect(_nextButton(tester), findsOneWidget);
    });

    testWidgets('the remembered song is not forced open in portrait', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, lastSongId: 3);
      expect(_heading('Charlie Song'), findsOneWidget);

      tester.view.physicalSize = tabletPortrait;
      await settleShell(tester);

      // The user never opened it, so rotating doesn't push a page.
      expect(find.byType(SongDetailScreen), findsNothing);
    });
  });

  group('the practice reminder', () {
    testWidgets('a tap opens practice', (tester) async {
      await pumpShell(tester, phonePortrait);
      ReminderNotificationService.emitPracticeTapForTesting();
      await settleShell(tester);
      expect(find.byType(LearningSessionScreen), findsOneWidget);
    });

    testWidgets('a tap during practice does not open a second one', (
      tester,
    ) async {
      final store = FakeLearningStore();
      store.learning[1] = LearningSong(
        songId: 1,
        addedAt: DateTime(2027, 1, 1),
      );
      await pumpShell(tester, phonePortrait, learningStore: store);
      for (var i = 0; i < 2; i++) {
        ReminderNotificationService.emitPracticeTapForTesting();
        await settleShell(tester);
      }
      expect(
        find.byType(LearningSessionScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('learn_next')), findsOneWidget);
    });

    testWidgets('starting the app from it opens practice', (tester) async {
      final original = ReminderNotificationService.practiceLaunchCheck;
      ReminderNotificationService.practiceLaunchCheck = () async => true;
      addTearDown(
        () => ReminderNotificationService.practiceLaunchCheck = original,
      );
      await pumpShell(tester, phonePortrait);
      expect(find.byType(LearningSessionScreen), findsOneWidget);
    });
  });

  group('the daily reminder', () {
    // The same song the Home card shows.
    String todaysTitle() =>
        testSongs[dailySongIndexForDate(DateTime.now(), testSongs.length)]
            .title;

    testWidgets("a tap opens today's song in the reading pane", (tester) async {
      await pumpShell(tester, tabletLandscape);
      expect(_readerHint(tester), findsOneWidget);

      ReminderNotificationService.emitTapForTesting();
      await settleShell(tester);
      expect(_heading(todaysTitle()), findsOneWidget);
    });

    testWidgets("a tap opens today's song as a page on a phone", (
      tester,
    ) async {
      await pumpShell(tester, phonePortrait);
      expect(find.byType(SongDetailScreen), findsNothing);

      ReminderNotificationService.emitTapForTesting();
      await settleShell(tester);
      expect(find.byType(SongDetailScreen), findsOneWidget);
      expect(_heading(todaysTitle()), findsOneWidget);
    });

    testWidgets("starting the app from the reminder opens today's song", (
      tester,
    ) async {
      final original = ReminderNotificationService.launchCheck;
      ReminderNotificationService.launchCheck = () async => true;
      addTearDown(() => ReminderNotificationService.launchCheck = original);

      await pumpShell(tester, phonePortrait);
      expect(find.byType(SongDetailScreen), findsOneWidget);
      expect(_heading(todaysTitle()), findsOneWidget);
    });

    testWidgets('a normal start does not open a song', (tester) async {
      await pumpShell(tester, phonePortrait);
      expect(find.byType(SongDetailScreen), findsNothing);
    });
  });

  group('Discover', () {
    const cardTitle = 'New here? See what the app can do';

    testWidgets('on a tablet, Try it and Back keep the navigation rail', (
      tester,
    ) async {
      await pumpShell(tester, tabletLandscape, showDiscoverCard: true);
      await tester.tap(find.text(cardTitle));
      await settleShell(tester);
      expect(find.byType(DiscoverScreen), findsOneWidget);
      expect(find.byType(NavigationRail), findsOneWidget);

      final tryFavorites = find.descendant(
        of: find.ancestor(
          of: find.text('Favorites'),
          matching: find.byType(RaisedTile),
        ),
        matching: find.text(_l10n(tester).discoverTryIt),
      );
      await tester.scrollUntilVisible(
        tryFavorites,
        200,
        scrollable: find
            .descendant(
              of: find.byType(DiscoverScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(tryFavorites);
      await tester.pump();
      await tester.tap(tryFavorites);
      await settleShell(tester);
      expect(find.byType(SongListScreen), findsOneWidget);
      expect(find.byType(NavigationRail), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settleShell(tester);
      expect(find.byType(SongListScreen), findsNothing);
      expect(find.byType(DiscoverScreen), findsOneWidget);
      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('the Home card is gone after it is closed', (tester) async {
      await pumpShell(tester, phonePortrait, showDiscoverCard: true);
      expect(find.text(cardTitle), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await settleShell(tester);
      expect(find.text(cardTitle), findsNothing);
    });
  });

  group('back button', () {
    testWidgets('on the first page of a tab it asks before exiting', (
      tester,
    ) async {
      await pumpShell(tester, phonePortrait);
      await tester.binding.handlePopRoute();
      await settleShell(tester);
      expect(find.text(_l10n(tester).exitAppTitle), findsOneWidget);
    });
  });

  group('no layout overflow', () {
    // Flutter turns a RenderFlex overflow into a test failure, so simply
    // showing every tab at every size, in both languages, is a broad check.
    const sizes = {
      'phone portrait': phonePortrait,
      'phone landscape': phoneLandscape,
      'tablet portrait': tabletPortrait,
      'tablet landscape': tabletLandscape,
    };
    for (final language in const ['en', 'ta']) {
      for (final entry in sizes.entries) {
        testWidgets('${entry.key}, $language', (tester) async {
          await pumpShell(
            tester,
            entry.value,
            language: language,
            lastSongId: 3,
          );
          final l10n = _l10n(tester);
          final tabs = [
            l10n.songs,
            l10n.learn,
            l10n.categories,
            l10n.myLibrary,
            l10n.more,
          ];
          for (final label in tabs) {
            await tester.tap(find.text(label).last);
            await settleShell(tester);
            expect(tester.takeException(), isNull, reason: '$label tab');
          }
        });
      }
    }
  });
}
