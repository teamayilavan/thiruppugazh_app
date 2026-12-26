import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/models/category_model.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/credits_screen.dart';
import 'package:thiruppugazh/ui/screens/privacy_policy_screen.dart';
import 'package:thiruppugazh/ui/screens/song_list_screen.dart';
import 'package:thiruppugazh/ui/screens/temple_songs_screen.dart';

import '../../support/fake_song_repo.dart';

/// Songs 1 and 2 at one temple; song 2 is a favorite until [unfavorite].
class _Repo extends FakeSongRepo {
  final favorites = <int>{2};

  List<Song> get _songs => [
    testSong(1, 'Alpha Song'),
    testSong(2, 'Bravo Song'),
  ];

  @override
  Future<List<Song>> getSongsByTemple(String templeName) async => _songs;

  @override
  Future<List<Song>> getSongsByCategoryId(int categoryId) async =>
      categoryId == 1
      ? _songs.where((s) => favorites.contains(s.id)).toList()
      : _songs;

  @override
  Future<List<Song>> getFavoriteSongs() async =>
      _songs.where((s) => favorites.contains(s.id)).toList();

  void unfavorite(int id) {
    favorites.remove(id);
    notifyListeners();
  }
}

Future<_Repo> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues({});
  final repo = _Repo();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SongRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
      ],
      child: MaterialApp(
        theme: lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Finder _heartIn(String title) => find.descendant(
  of: find.widgetWithText(ListTile, title),
  matching: find.byIcon(Icons.favorite),
);

void main() {
  testWidgets("a temple's songs show the heart on favorites, kept current", (
    tester,
  ) async {
    final repo = await _pump(
      tester,
      const TempleSongsScreen(templeName: 'பழநி'),
    );
    expect(_heartIn('Bravo Song'), findsOneWidget);
    expect(_heartIn('Alpha Song'), findsNothing);

    repo.unfavorite(2);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsNothing);
  });

  testWidgets('your own category shows hearts; Favorites itself does not', (
    tester,
  ) async {
    await _pump(
      tester,
      SongListScreen(category: Category(id: 7, name: 'Morning')),
    );
    expect(_heartIn('Bravo Song'), findsOneWidget);

    await _pump(
      tester,
      SongListScreen(category: Category(id: 1, name: 'Favorites')),
    );
    expect(find.text('Bravo Song'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNothing);
  });

  testWidgets('Credits begins with the dedications, in order', (tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, const CreditsScreen());
    final tops = [
      for (final name in [
        'Thirumuruga Peruman',
        'Arunagirinathar',
        'Senthil Aandavan Adimai',
        'Uma Maheswari',
        'Thiruppugazh Adimai',
        'Lakshmi Narasiman',
        'Arunagirichelvar',
        'Magendran Balakisten',
        'Sri Gopala Sundaram',
      ])
        tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops, [...tops]..sort());
    FontWeight? weight(String text) =>
        tester.widget<Text>(find.text(text)).style?.fontWeight;
    expect(weight('Arunagirinathar'), FontWeight.bold);
    expect(weight('Uma Maheswari'), FontWeight.bold);
    expect(weight('Senthil Aandavan Adimai'), isNot(FontWeight.bold));
    // A line between the first two, and one before the devotees.
    double line(int i) => tester.getTopLeft(find.byType(Divider).at(i)).dy;
    expect(line(0), inExclusiveRange(tops[0], tops[1]));
    expect(line(1), inExclusiveRange(tops[1], tops[2]));
  });

  testWidgets('Credits ends with Muruga devotees worldwide, with dividers', (
    tester,
  ) async {
    await _pump(tester, const CreditsScreen());
    await tester.scrollUntilVisible(
      find.text('Muruga devotees worldwide'),
      300,
    );
    expect(find.text('Muruga devotees worldwide'), findsOneWidget);
    expect(
      find.text('For their devotion, prayers and support'),
      findsOneWidget,
    );
    expect(find.byType(Divider), findsWidgets);
  });

  testWidgets('Favorites and Privacy Policy titles follow the app language', (
    tester,
  ) async {
    const ta = Locale('ta');
    await _pump(
      tester,
      SongListScreen(category: Category(id: 1, name: 'Favorites')),
      locale: ta,
    );
    final appBarTitle = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(Text),
    );
    expect(tester.widget<Text>(appBarTitle).data, 'பிடித்தவை');

    await _pump(tester, const PrivacyPolicyScreen(), locale: ta);
    expect(tester.widget<Text>(appBarTitle).data, 'தனியுரிமைக் கொள்கை');

    // A category the user named keeps its own name.
    await _pump(
      tester,
      SongListScreen(category: Category(id: 7, name: 'Morning')),
      locale: ta,
    );
    expect(tester.widget<Text>(appBarTitle).data, 'Morning');
  });

  testWidgets('a song taken out of Favorites leaves the open list', (
    tester,
  ) async {
    final repo = await _pump(
      tester,
      SongListScreen(category: Category(id: 1, name: 'Favorites')),
    );
    expect(find.text('Bravo Song'), findsOneWidget);
    repo.unfavorite(2);
    await tester.pumpAndSettle();
    expect(find.text('Bravo Song'), findsNothing);
  });
}
