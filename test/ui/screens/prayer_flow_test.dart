import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/models/prayer_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/services/daily_song_service.dart';
import 'package:thiruppugazh/ui/screens/prayer_list_screen.dart';
import 'package:thiruppugazh/ui/screens/prayers_screen.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_prayers.dart';
import '../../support/fake_song_repo.dart';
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

/// A prayer's page in the feed, when it is the one on screen.
Finder _page(int key) => find.byKey(ValueKey('prayer_page_$key')).hitTestable();

Future<void> _openFromHome(WidgetTester tester) async {
  await pumpShell(tester, phonePortrait);
  await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));
}

/// Taps a side dot where it is: ensureVisible would scroll the feed itself.
Future<void> _tapDot(WidgetTester tester, String side) async {
  await tester.tap(find.byKey(ValueKey('prayer_dot_$side')).hitTestable());
  await settleShell(tester);
}

Future<void> _fling(WidgetTester tester, Offset by) async {
  await tester.fling(find.byType(PageView).first, by, 1500);
  await settleShell(tester);
}

/// Text inside lines drawn as rich text, where the asking word is its own span.
Finder _line(String text) => find.textContaining(text, findRichText: true);

void main() {
  test('a prayer is named by its first two words, gap marks skipped', () {
    Prayer named(String line) => Prayer.fromJson({
      'key': '1',
      'song': 1,
      'title': '',
      'place': '',
      'lines': [line],
      'word': '',
      'meaning': '',
      'first_verse': 0,
      'last_verse': 0,
    });
    expect(prayerOpening(named('நாடா பிறப்புமுடி யாதோ')), 'நாடா பிறப்புமுடி');
    expect(
      prayerOpening(named('– நாயேன் ...... அரற்றுமொழி')),
      'நாயேன் அரற்றுமொழி',
    );
  });

  testWidgets("Home's prayer opens the feed at today's prayer", (tester) async {
    await pumpShell(tester, phonePortrait);
    expect(find.text(_l10n(tester).todaysPrayer), findsOneWidget);
    expect(find.text(_l10n(tester).todaysSong), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));

    expect(find.byType(PrayersScreen), findsOneWidget);
    expect(_page(_today + 1), findsOneWidget);
    expect(_line('grant me $_todaysWord').hitTestable(), findsOneWidget);
  });

  testWidgets("Home's prayer card shows only two words and folded hands", (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait);
    final card = find.byKey(const ValueKey('home_todays_prayer'));
    expect(
      find.descendant(of: card, matching: find.text('\u{1F64F}')),
      findsOneWidget,
    );
    // Two words and an ellipsis, not the prayer's lines.
    expect(
      find.descendant(of: card, matching: find.textContaining('\u2026')),
      findsOneWidget,
    );
    expect(find.textContaining('grant me $_todaysWord'), findsNothing);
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

  testWidgets('a short prayer sits in the middle of the screen', (
    tester,
  ) async {
    await _openFromHome(tester);
    final page = tester.getRect(
      find.byKey(ValueKey('prayer_page_${_today + 1}')),
    );
    final line = tester.getRect(_line('grant me $_todaysWord'));
    expect(line.top, greaterThan(page.top + page.height / 4));
    expect(line.bottom, lessThan(page.bottom - page.height / 4));
  });

  testWidgets('the title is centred, with the place and number below', (
    tester,
  ) async {
    await _openFromHome(tester);
    final key = _today + 1;
    final title = find.text('Prayer title $key').hitTestable();
    final place = find.text('Place $key · Song $key').hitTestable();
    expect(title, findsOneWidget);
    expect(place, findsOneWidget);
    expect(tester.widget<Text>(title).textAlign, TextAlign.center);
    expect(tester.widget<Text>(place).textAlign, TextAlign.center);
    expect(
      tester.getTopLeft(place).dy,
      greaterThan(tester.getTopLeft(title).dy),
    );
    final page = tester.getRect(find.byKey(ValueKey('prayer_page_$key')));
    expect(tester.getCenter(title).dx, closeTo(page.center.dx, 1));
    final line = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText() == 'grant me $_todaysWord',
    );
    expect(tester.widget<RichText>(line).textAlign, TextAlign.center);
  });

  testWidgets('the dots sit close together', (tester) async {
    await _openFromHome(tester);
    final lines = tester.getCenter(
      find.byKey(const ValueKey('prayer_dot_lines')).hitTestable(),
    );
    final meaning = tester.getCenter(
      find.byKey(const ValueKey('prayer_dot_meaning')).hitTestable(),
    );
    expect(meaning.dx - lines.dx, lessThanOrEqualTo(20));
  });

  testWidgets('swiping up shows the other prayer, down goes back', (
    tester,
  ) async {
    await _openFromHome(tester);
    await _fling(tester, const Offset(0, -400));
    expect(_page(2 - _today), findsOneWidget);
    expect(_page(_today + 1), findsNothing);
    await _fling(tester, const Offset(0, 400));
    expect(_page(_today + 1), findsOneWidget);
  });

  testWidgets('swiping left shows the meaning, right the lines', (
    tester,
  ) async {
    await _openFromHome(tester);
    await _fling(tester, const Offset(-300, 0));
    expect(find.text('meaning of $_todaysWord').hitTestable(), findsOneWidget);
    expect(_line('grant me $_todaysWord').hitTestable(), findsNothing);
    await _fling(tester, const Offset(300, 0));
    expect(_line('grant me $_todaysWord').hitTestable(), findsOneWidget);
  });

  testWidgets('the dots flip sides', (tester) async {
    await _openFromHome(tester);
    await _tapDot(tester, 'meaning');
    expect(find.text('meaning of $_todaysWord').hitTestable(), findsOneWidget);
    await _tapDot(tester, 'lines');
    expect(_line('grant me $_todaysWord').hitTestable(), findsOneWidget);
  });

  testWidgets('a prayer without a meaning has no dots', (tester) async {
    final json = jsonEncode([
      {
        'key': '1',
        'song': 1,
        'title': 'Prayer title 1',
        'place': '',
        'lines': ['first alpha line', 'grant me alpha'],
        'word': 'alpha',
        'meaning': '',
        'first_verse': 0,
        'last_verse': 0,
      },
    ]);
    await pumpShell(tester, phonePortrait, prayers: fakePrayerService(json));
    await _openAll(tester);
    expect(_page(1), findsOneWidget);
    expect(find.byKey(const ValueKey('prayer_dot_meaning')), findsNothing);
    expect(find.byKey(const ValueKey('prayer_learn')), findsOneWidget);
  });

  testWidgets('the feed shows an error when the prayers cannot be read', (
    tester,
  ) async {
    await pumpShell(
      tester,
      phonePortrait,
      prayers: fakePrayerService('broken'),
    );
    await _openAll(tester);
    expect(find.text(_l10n(tester).prayersLoadFailed), findsOneWidget);
  });

  testWidgets('the list opens a prayer in the feed', (tester) async {
    await pumpShell(tester, phonePortrait);
    await _openAll(tester);
    await _tap(tester, find.byKey(const ValueKey('prayers_list')));

    expect(find.byType(PrayerListScreen), findsOneWidget);
    final one = find.byKey(const ValueKey('prayer_row_1'));
    final two = find.byKey(const ValueKey('prayer_row_2'));
    expect(tester.getTopLeft(one).dy, lessThan(tester.getTopLeft(two).dy));
    // Each row names its prayer by the first two words of its first line.
    expect(
      find.descendant(of: one, matching: find.text('first alpha')),
      findsOneWidget,
    );
    expect(find.text('first alpha line'), findsNothing);

    await _tap(tester, two);
    expect(find.byType(PrayerListScreen), findsNothing);
    expect(_page(2), findsOneWidget);
  });

  testWidgets('back from the list keeps the feed where it was', (tester) async {
    await _openFromHome(tester);
    await _tap(tester, find.byKey(const ValueKey('prayers_list')));
    await tester.pageBack();
    await settleShell(tester);
    expect(find.byType(PrayerListScreen), findsNothing);
    expect(_page(_today + 1), findsOneWidget);
  });

  testWidgets('the heart keeps a prayer as a favorite, and takes it back', (
    tester,
  ) async {
    final repo = FakeSongRepo();
    await pumpShell(tester, phonePortrait, repo: repo);
    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));
    final heart = find.byKey(const ValueKey('prayer_favorite'));

    await _tap(tester, heart);
    expect(repo.prayerFavorites, {'${_today + 1}'});
    expect(
      find.descendant(of: heart, matching: find.byIcon(Icons.favorite)),
      findsOneWidget,
    );

    await _tap(tester, heart);
    expect(repo.prayerFavorites, isEmpty);
    expect(
      find.descendant(of: heart, matching: find.byIcon(Icons.favorite_border)),
      findsOneWidget,
    );
  });

  testWidgets('the list shows favorite prayers first', (tester) async {
    final repo = FakeSongRepo()..prayerFavorites.add('2');
    await pumpShell(tester, phonePortrait, repo: repo);
    await _openAll(tester);
    await _tap(tester, find.byKey(const ValueKey('prayers_list')));

    final one = find.byKey(const ValueKey('prayer_row_1'));
    final two = find.byKey(const ValueKey('prayer_row_2'));
    expect(tester.getTopLeft(two).dy, lessThan(tester.getTopLeft(one).dy));
    expect(
      find.descendant(of: two, matching: find.byIcon(Icons.favorite)),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('a prayer is shared with its source and the app links', (
    tester,
  ) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    String? shared;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      shared = (call.arguments as Map)['text'] as String?;
      return 'ok';
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await _openFromHome(tester);
    await _tap(tester, find.byKey(const ValueKey('prayer_share')));

    final song = _today + 1;
    expect(shared, contains('grant me $_todaysWord'));
    expect(shared, contains('meaning of $_todaysWord'));
    expect(shared, contains('Prayer title $song · Place $song · Song $song'));
    expect(shared, contains('/song/$song'));
    expect(shared, contains(AppConstants.playStoreUrl));
  });

  testWidgets('a prayer opens its song', (tester) async {
    await _openFromHome(tester);
    await _tap(tester, find.byKey(const ValueKey('prayer_open_song')));
    expect(find.byType(SongDetailScreen), findsOneWidget);
  });

  testWidgets("a prayer's verses are added to learning", (tester) async {
    final store = FakeLearningStore();
    await pumpShell(tester, phonePortrait, learningStore: store);
    await _tap(tester, find.byKey(const ValueKey('home_todays_prayer')));
    await _tap(tester, find.byKey(const ValueKey('prayer_learn')));

    expect(store.learning.keys, [_today + 1]);
    expect(store.learning[_today + 1]!.lastVerse, isNull);
    expect(find.text(_l10n(tester).prayerInLearning), findsOneWidget);
    expect(find.text(_l10n(tester).learnAdded), findsOneWidget);
  });

  testWidgets('a swipe that reaches the end of a long prayer stops there', (
    tester,
  ) async {
    final line = 'திகழ் புகழ் கற்றுச் சொற்கள் பயிற்றித் திருவடியைப் ' * 2;
    final json = jsonEncode([
      for (final song in [1, 2])
        {
          'key': '$song',
          'song': song,
          'title': 'Prayer title $song',
          'place': '',
          'lines': [for (var i = 0; i < 13; i++) line],
          'word': 'புகழ்',
          'meaning': 'meaning $song',
          'first_verse': 0,
          'last_verse': 0,
        },
    ]);
    await pumpShell(
      tester,
      const Size(320, 640),
      prayers: fakePrayerService(json),
    );
    await _openAll(tester);
    final first = _page(1).evaluate().isNotEmpty ? 1 : 2;
    final text = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byKey(ValueKey('prayer_page_$first')),
            matching: find.byType(Scrollable),
          ),
        )
        .firstWhere((s) => s.widget.axisDirection == AxisDirection.down)
        .position;
    text.jumpTo(text.maxScrollExtent - 150);
    await tester.pump();

    // One swipe longer than what is left: it ends at the last line.
    await tester.drag(find.byType(PageView).first, const Offset(0, -300));
    await settleShell(tester);
    expect(_page(first), findsOneWidget);
    expect(text.pixels, text.maxScrollExtent);

    // The next swipe, from the end, moves on.
    await tester.drag(find.byType(PageView).first, const Offset(0, -300));
    await settleShell(tester);
    expect(_page(3 - first), findsOneWidget);
  });

  testWidgets('long Tamil prayers fit a small phone and still swipe', (
    tester,
  ) async {
    const words = 'திகழ் புகழ் கற்றுச் சொற்கள் பயிற்றித் திருவடியைப் பற்றித் ';
    final line = (words * 2).substring(0, 100);
    final json = jsonEncode([
      for (final song in [1, 2])
        {
          'key': '$song',
          'song': song,
          'title': 'கருவடைந்து பத்துற்ற திங்கள் வயிறிருந்து',
          'place': 'திருப்பரங்குன்றம்',
          'lines': [for (var i = 0; i < 13; i++) line],
          'word': 'புகழ்',
          'meaning': (words * 30).substring(0, 1200),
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
    await _openAll(tester);
    expect(tester.takeException(), isNull);
    final first = _page(1).evaluate().isNotEmpty ? 1 : 2;
    for (var i = 0; i < 15 && _page(3 - first).evaluate().isEmpty; i++) {
      await tester.drag(find.byType(PageView).first, const Offset(0, -300));
      await settleShell(tester);
    }
    expect(_page(3 - first), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
