import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/models/category_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/categories_screen.dart';
import 'package:thiruppugazh/ui/screens/temples_screen.dart';
import 'package:thiruppugazh/ui/widgets/raised_tile.dart';

import '../../support/fake_song_repo.dart';

class _Repo extends FakeSongRepo {
  _Repo({this.categories = const [], this.temples = const []});

  final List<Category> categories;
  final List<Map<String, dynamic>> temples;

  @override
  Future<List<Category>> getAllCategories() async => categories;

  @override
  Future<List<Map<String, dynamic>>> getAllTemples() async => temples;
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  SongRepository repo, {
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SongRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
      ],
      child: MaterialApp(
        theme: lightTheme,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _favorites = Category(id: 1, name: 'Favorites', songCount: 6);

void main() {
  group('Categories', () {
    testWidgets('a reload keeps the list on screen, with no spinner', (
      tester,
    ) async {
      final repo = _Repo(categories: [_favorites]);
      await _pump(tester, const CategoriesScreen(), repo);
      repo.refresh();
      // The very next frame, before the new list has arrived.
      await tester.pump(Duration.zero);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('with none of your own: Favorites, then a create message', (
      tester,
    ) async {
      await _pump(
        tester,
        const CategoriesScreen(),
        _Repo(categories: [_favorites]),
      );

      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Your categories'), findsOneWidget);
      expect(
        find.text("You haven't created any categories yet"),
        findsOneWidget,
      );
      // The message carries the only create button.
      expect(
        find.widgetWithText(RaisedAction, 'Create Category'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('new_category')), findsNothing);

      await tester.tap(find.text('Create Category'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('with categories: the list and a labelled New category', (
      tester,
    ) async {
      await _pump(
        tester,
        const CategoriesScreen(),
        _Repo(
          categories: [
            _favorites,
            Category(id: 2, name: 'Learn this month', songCount: 3),
          ],
        ),
      );

      expect(find.text('Learn this month'), findsOneWidget);
      expect(find.text("You haven't created any categories yet"), findsNothing);
      expect(find.widgetWithText(RaisedAction, 'New category'), findsOneWidget);
      // Only Favorites and New category stand up from the page.
      final raised = find.byWidgetPredicate((w) => w is RaisedTile && w.raised);
      expect(raised, findsNWidgets(2));
      expect(
        find.descendant(of: raised, matching: find.text('Favorites')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: raised, matching: find.text('New category')),
        findsOneWidget,
      );
    });

    testWidgets('Tamil lays out without overflow', (tester) async {
      await _pump(
        tester,
        const CategoriesScreen(),
        _Repo(categories: [_favorites]),
        language: 'ta',
      );
      expect(tester.takeException(), isNull);
      expect(find.text('உங்கள் வகைகள்'), findsOneWidget);
    });
  });

  group('Temples', () {
    final temples = [
      {'name': 'திருச்செந்தூர்', 'english_name': null, 'song_count': 84},
      {'name': 'அத்திக்கரை', 'english_name': null, 'song_count': 1},
    ];

    testWidgets('lists all temples with a counted heading', (tester) async {
      await _pump(tester, const TemplesScreen(), _Repo(temples: temples));

      expect(find.text('All temples (2)'), findsOneWidget);
      // One song is "1 song", not "1 songs".
      expect(find.text('1 song'), findsOneWidget);
      // திருச்செந்தூர் is both an abode tile and a list row.
      expect(find.text('84 songs'), findsNWidgets(2));
    });

    testWidgets('Tamil lays out without overflow', (tester) async {
      await _pump(
        tester,
        const TemplesScreen(),
        _Repo(temples: temples),
        language: 'ta',
      );
      expect(tester.takeException(), isNull);
      expect(find.text('1 பாடல்'), findsOneWidget);
    });
  });

  testWidgets('TalkBack reads a category name and its count once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const CategoriesScreen(),
      _Repo(
        categories: [
          _favorites,
          Category(id: 2, name: 'Morning', songCount: 3),
        ],
      ),
    );
    for (final (name, hint) in [
      ('Favorites', '6 songs'),
      ('Morning', '3 songs'),
    ]) {
      final node = tester.getSemantics(find.text(name));
      expect(node.label, name);
      expect(node.hint, hint);
      expect(node.flagsCollection.isButton, isTrue);
    }
    semantics.dispose();
  });
}
