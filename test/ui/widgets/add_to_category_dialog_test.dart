import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/category_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/add_to_category_dialog.dart';

import '../../support/fake_song_repo.dart';

class _Repo extends FakeSongRepo {
  _Repo({this.own = true});

  final bool own;
  int categoryQueries = 0;
  final added = <int>[];
  final created = <String>[];

  @override
  Future<List<Category>> getAllCategories() async {
    categoryQueries++;
    return [
      Category(id: 1, name: 'Favorites'),
      if (own) Category(id: 2, name: 'Morning'),
    ];
  }

  @override
  Future<void> addSongToCategory(int songId, int categoryId) async =>
      added.add(categoryId);

  @override
  Future<void> removeSongFromCategory(int songId, int categoryId) async {}

  @override
  Future<int> createCategory(String name) async {
    created.add(name);
    return 10 + created.length;
  }
}

Future<void> _typeNew(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(const ValueKey('add_category_new')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), name);
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
}

Future<_Repo> _pump(WidgetTester tester, {bool own = true}) async {
  final repo = _Repo(own: own);
  await tester.pumpWidget(
    ChangeNotifierProvider<SongRepository>.value(
      value: repo,
      child: MaterialApp(
        theme: lightTheme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AddToCategoryDialog(
            song: testSong(1, 'Alpha Song'),
            songLabel: 'Alpha Song · Palani',
            currentCategoryIds: const [],
            onCategoryIdsChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('a Tamil-only new category name is accepted', (tester) async {
    await _pump(tester);

    await _typeNew(tester, 'முருகன்');

    // Added to the pending list (shown as a checked row) with no error.
    expect(find.text('முருகன்'), findsWidgets);
    expect(find.text('Please enter a valid category name.'), findsNothing);
  });

  testWidgets('a name with no letters or digits is refused', (tester) async {
    await _pump(tester);

    await _typeNew(tester, '!!');

    expect(find.text('Please enter a valid category name.'), findsOneWidget);
  });

  testWidgets('keyboard frames keep ticked categories and do not re-query', (
    tester,
  ) async {
    final repo = await _pump(tester);
    expect(repo.categoryQueries, 1);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );

    // The keyboard opening changes the view insets on every frame.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    expect(repo.categoryQueries, 1);
  });

  testWidgets('lists own categories, not Favorites, with the song named', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Alpha Song · Palani'), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Favorites'), findsNothing);
    expect(find.text('New category'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
  });

  testWidgets(
    'with no categories yet it says so and still offers New category',
    (tester) async {
      await _pump(tester, own: false);
      expect(
        find.text("You haven't created any categories yet"),
        findsOneWidget,
      );
      expect(find.byType(CheckboxListTile), findsNothing);
      await _typeNew(tester, 'Evening');
      // The new name joins the list ticked, the message goes, the row is back.
      expect(find.text("You haven't created any categories yet"), findsNothing);
      final tile = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(tile.value, isTrue);
      expect(find.byKey(const ValueKey('add_category_new')), findsOneWidget);
    },
  );

  testWidgets('nothing is stored until Save; Save stores ticks and new names', (
    tester,
  ) async {
    final repo = await _pump(tester);
    await tester.tap(find.text('Morning'));
    await _typeNew(tester, 'Evening');
    expect(repo.added, isEmpty);
    expect(repo.created, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repo.created, ['Evening']);
    expect(repo.added, containsAll([2, 11]));
  });
}
