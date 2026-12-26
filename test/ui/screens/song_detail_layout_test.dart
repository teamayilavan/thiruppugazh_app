import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/data/models/highlight_model.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/keep_screen_on_provider.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/reading_state_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';

import '../../support/fake_song_repo.dart';
import '../../support/fake_learning_store.dart';

/// A highlight saved when 'line two' was line 5, before a correction.
class _MovedHighlightRepo extends FakeSongRepo {
  @override
  Future<List<Highlight>> getHighlightsForSong(int songId) async => [
    Highlight(
      id: 1,
      songId: songId,
      verseIndex: 5,
      textContent: 'line two',
      createdAt: DateTime(2026),
    ),
  ];
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  String language = 'en',
  bool recordOpened = true,
  SongRepository? repo,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});

  final reading = ReadingStateProvider();
  await tester.runAsync(() => reading.ready);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SongRepository>.value(
          value: repo ?? FakeSongRepo(),
        ),
        ChangeNotifierProvider(create: (_) => LyricsFontSizeProvider()),
        ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
        ChangeNotifierProvider(
          create: (_) => LearningProvider(
            store: FakeLearningStore(),
            songs: FakeSongRepo(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => KeepScreenOnProvider()),
        ChangeNotifierProvider.value(value: reading),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        theme: lightTheme,
        home: SongDetailScreen(
          song: testSong(
            3,
            'Charlie Song',
            words: const ['word one', 'word two'],
            meanings: const ['meaning one', 'meaning two'],
          ),
          recordOpened: recordOpened,
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a highlight stays on its line when the lyrics moved', (
    tester,
  ) async {
    await _pump(tester, const Size(400, 800), repo: _MovedHighlightRepo());
    final marked = <String>[];
    for (final e in find.byType(SelectableText).evaluate()) {
      (e.widget as SelectableText).textSpan?.visitChildren((span) {
        if (span is TextSpan && span.style?.backgroundColor != null) {
          marked.add(span.text ?? '');
        }
        return true;
      });
    }
    expect(marked.toSet(), {'line two'});
  });

  group('song page columns', () {
    // Lyrics and meanings sit side by side only on a tablet-sized window that
    // is wide enough; the divider between the columns is the tell.
    testWidgets('two columns on a wide tablet', (tester) async {
      await _pump(tester, const Size(1000, 1200));
      expect(find.byType(VerticalDivider), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one column on a narrower tablet', (tester) async {
      await _pump(tester, const Size(700, 1200));
      expect(find.byType(VerticalDivider), findsNothing);
    });

    testWidgets('one column on a phone held upright', (tester) async {
      await _pump(tester, const Size(400, 800));
      expect(find.byType(VerticalDivider), findsNothing);
    });

    testWidgets('one column on a phone held sideways, however wide', (
      tester,
    ) async {
      // Wide but short: not a large screen, so it stays a single column.
      await _pump(tester, const Size(900, 400));
      expect(find.byType(VerticalDivider), findsNothing);
    });

    for (final language in const ['en', 'ta']) {
      for (final size in const [
        Size(1000, 1200),
        Size(700, 1200),
        Size(400, 800),
      ]) {
        testWidgets('no overflow at ${size.width.toInt()} wide, $language', (
          tester,
        ) async {
          await _pump(tester, size, language: language);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('song page bars', () {
    testWidgets('app bar has Learn and Chanting only; no floating buttons', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      expect(find.byType(FloatingActionButton), findsNothing);
      final appBar = find.byType(AppBar);
      expect(
        find.descendant(
          of: appBar,
          matching: find.byTooltip(l10n.chantingMode),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: appBar,
          matching: find.byTooltip(l10n.learnByHeart),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: appBar, matching: find.byType(IconButton)),
        findsNWidgets(2),
      );
    });

    testWidgets('share text and share link are in the button group', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      for (final label in [l10n.addLink, l10n.shareText, l10n.shareLink]) {
        await tester.scrollUntilVisible(
          find.text(label),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('bottom bar holds favorite, add to category and note', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      for (final key in const [
        'song_favorite_button',
        'song_category_button',
        'song_note_button',
      ]) {
        final button = find.byKey(ValueKey(key));
        expect(button, findsOneWidget);
        // At least 48 px tall, for an easy tap.
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
      expect(find.byTooltip(l10n.addToFavorites), findsOneWidget);
      expect(find.text(l10n.songNote), findsOneWidget);
    });

    testWidgets('the note button opens the note editor', (tester) async {
      await _pump(tester, const Size(400, 800));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      await tester.tap(find.byKey(const ValueKey('song_note_button')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(l10n.songNote),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.enterThoughts), findsOneWidget);

      // A stray tap above the sheet keeps it, and what was typed.
      await tester.enterText(find.byType(TextField), 'a thought');
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('a thought'), findsOneWidget);

      // The close button asks, then leaves without saving.
      await tester.tap(find.byKey(const ValueKey('note_sheet_close')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tap(find.text(l10n.discardNote));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('tapping favorite saves it and shows it as favorite', (
      tester,
    ) async {
      final repo = _FavoriteRepo();
      await _pump(tester, const Size(400, 800), repo: repo);
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      await tester.tap(find.byKey(const ValueKey('song_favorite_button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      expect(repo.favoriteCalls, [(3, true)]);
      expect(find.byTooltip(l10n.removeFromFavorites), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('the lyrics switch at the top changes the lyrics language', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final provider = Provider.of<LyricsLanguageProvider>(
        tester.element(find.byType(SongDetailScreen)),
        listen: false,
      );
      expect(provider.lyricsLanguage, LyricsLanguage.tamil);
      await tester.tap(find.text('English'));
      await tester.pump();
      expect(provider.lyricsLanguage, LyricsLanguage.english);
    });

    testWidgets('the title moves into the app bar once scrolled', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final inAppBar = find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Charlie Song'),
      );
      expect(inAppBar, findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pump();
      expect(inAppBar, findsOneWidget);
    });
  });

  testWidgets('shows the current favorite state, not a stale copy', (
    tester,
  ) async {
    // The page is handed a copy that says "not favorite", while the
    // database says it is (it was favorited after the copy was loaded).
    await _pump(tester, const Size(400, 800), repo: _NowFavoriteRepo());
    final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
    expect(find.byTooltip(l10n.removeFromFavorites), findsOneWidget);
  });

  group('recording the song as read', () {
    testWidgets('opening a song records it for the Continue card', (
      tester,
    ) async {
      await _pump(tester, const Size(400, 800));
      final reading = Provider.of<ReadingStateProvider>(
        tester.element(find.byType(SongDetailScreen)),
        listen: false,
      );
      expect(reading.lastSongId, 3);
    });

    testWidgets('a restored song in the pane is not recorded', (tester) async {
      await _pump(tester, const Size(400, 800), recordOpened: false);
      final reading = Provider.of<ReadingStateProvider>(
        tester.element(find.byType(SongDetailScreen)),
        listen: false,
      );
      expect(reading.lastSongId, isNull);
    });
  });
}

/// Records favorite changes instead of touching a database.
class _FavoriteRepo extends FakeSongRepo {
  final List<(int, bool)> favoriteCalls = [];

  @override
  Future<void> toggleFavorite(int songId, bool isFavorite) async {
    favoriteCalls.add((songId, isFavorite));
  }
}

/// Song 3 has since been marked favorite in the database.
class _NowFavoriteRepo extends FakeSongRepo {
  @override
  Future<Song?> getSongById(int id) async {
    final s = await super.getSongById(id);
    if (s == null || id != 3) return s;
    return Song(
      id: s.id,
      kaumaramId: s.kaumaramId,
      title: s.title,
      place: s.place,
      tune: s.tune,
      lyrics: s.lyrics,
      lyricsList: s.lyricsList,
      tuneList: s.tuneList,
      words: s.words,
      meanings: s.meanings,
      pathavurai: s.pathavurai,
      patham: s.patham,
      isFavorite: true,
    );
  }
}
