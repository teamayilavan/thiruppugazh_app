import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/models/category_model.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/categories_screen.dart';
import 'package:thiruppugazh/ui/screens/contact_screen.dart';
import 'package:thiruppugazh/ui/screens/credits_screen.dart';
import 'package:thiruppugazh/ui/widgets/error_display_widget.dart';
import 'package:thiruppugazh/ui/screens/highlights_notes_screen.dart';
import 'package:thiruppugazh/ui/screens/search_screen.dart';
import 'package:thiruppugazh/ui/screens/song_list_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';

import '../../support/fake_song_repo.dart';

class _Repo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByCategoryId(int categoryId) async => [];

  @override
  Future<List<Category>> getAllCategories() async => [
    Category(id: 1, name: 'Favorites', songCount: 0),
  ];
}

Future<AppLocalizations> _pump(
  WidgetTester tester,
  Widget screen, {
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final mascot = MascotProvider();
  await mascot.ready;
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SongRepository>.value(value: _Repo()),
        ChangeNotifierProvider.value(value: mascot),
        ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
      ],
      child: MaterialApp(
        theme: lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
}

Mascot _face(WidgetTester tester) =>
    tester.widget<MascotFace>(find.byType(MascotFace)).face;

void main() {
  testWidgets('search: searching before typing, worried at no match', (
    tester,
  ) async {
    await _pump(tester, const SearchScreen());
    expect(_face(tester), Mascot.searching);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_face(tester), Mascot.worried);
  });

  testWidgets('search: he stays above the recent searches', (tester) async {
    await _pump(
      tester,
      const SearchScreen(),
      prefs: {AppConstants.recentSearchesPrefsKey: '["alpha"]'},
    );
    expect(find.text('alpha'), findsOneWidget);
    expect(_face(tester), Mascot.searching);
  });

  testWidgets('categories with none of your own: reading', (tester) async {
    await _pump(tester, const CategoriesScreen());
    expect(_face(tester), Mascot.reading);
  });

  testWidgets('an empty category: reading', (tester) async {
    await _pump(
      tester,
      SongListScreen(category: Category(id: 7, name: 'Morning')),
    );
    expect(_face(tester), Mascot.reading);
  });

  testWidgets('empty Favorites: waiting', (tester) async {
    await _pump(
      tester,
      SongListScreen(category: Category(id: 1, name: 'Favorites')),
    );
    expect(_face(tester), Mascot.waiting);
  });

  testWidgets('Credits: vanakkam; Contact: wink', (tester) async {
    await _pump(tester, const CreditsScreen());
    expect(_face(tester), Mascot.vanakkam);
    await _pump(tester, const ContactScreen());
    expect(_face(tester), Mascot.wink);
  });

  testWidgets('a page that could not load: sorry, fitting a short screen', (
    tester,
  ) async {
    await _pump(
      tester,
      Scaffold(body: ErrorDisplayWidget(errorMessage: 'x', onRetry: () {})),
    );
    expect(_face(tester), Mascot.sorry);
    tester.view.physicalSize = const Size(800, 320);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty Library tabs: calm, writing, listening', (tester) async {
    final l10n = await _pump(tester, const HighlightsNotesScreen());
    expect(_face(tester), Mascot.calm);
    await tester.tap(find.text(l10n.notes));
    await tester.pumpAndSettle();
    expect(_face(tester), Mascot.writing);
    await tester.tap(find.text(l10n.links));
    await tester.pumpAndSettle();
    expect(_face(tester), Mascot.listening);
  });
}
