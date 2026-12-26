import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/keep_screen_on_provider.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/reading_state_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/play_screen.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';
import 'package:thiruppugazh/ui/widgets/adaptive_layout.dart';
import 'package:thiruppugazh/utils/quiz_questions.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';
import '../../support/shell_harness.dart';

Song _playable(int id) => learningSong(
  id: id,
  lyrics: [for (var i = 0; i < 8; i++) 'பாடல் $id வரி ${'அஆஇஈஉஊஎஏ'[i]}'],
);

/// As [_PlayableRepo], with English lyrics that match.
class _EnglishRepo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids)
      learningSong(
        id: id,
        lyrics: _playable(id).lyricsList,
        english: [for (var i = 0; i < 8; i++) 'song $id ${'abcdefgh'[i]}'],
      ),
  ];
}

/// Serves playable songs for any id, so the starter list fills a quick round.
class _PlayableRepo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids) _playable(id),
  ];
}

/// A database that cannot be read.
class _BrokenRepo extends FakeSongRepo {
  @override
  Future<List<Song>> getFavoriteSongs() async => throw StateError('damaged');
}

/// Answers slowly, so a second tap lands while the first still loads.
class _SlowRepo extends _PlayableRepo {
  @override
  Future<List<Song>> getFavoriteSongs() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const [];
  }
}

Future<void> _pumpSong(
  WidgetTester tester,
  Song song, {
  ReaderNavigation? nav,
  Size size = const Size(400, 800),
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
        ChangeNotifierProvider<SongRepository>.value(value: FakeSongRepo()),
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
        theme: lightTheme,
        home: SongDetailScreen(song: song, readerNavigation: nav),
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

const _playKey = ValueKey('song_play_button');

void main() {
  group('song page', () {
    testWidgets('Play opens a round of this song', (tester) async {
      await _pumpSong(tester, _playable(228));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      final button = tester.widget<IconButton>(find.byKey(_playKey));
      expect(button.tooltip, l10n.play);
      expect(
        find.descendant(
          of: find.byKey(_playKey),
          matching: find.byIcon(Icons.extension_outlined),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(_playKey));
      await tester.pumpAndSettle();
      final play = tester.widget<PlayScreen>(find.byType(PlayScreen));
      expect(play.title, 'பாடல் 228');
      expect(play.questions, isNotEmpty);
      expect(play.questions.every((q) => q.songId == 228), isTrue);
    });

    testWidgets('no Play for a damaged or very short song', (tester) async {
      await _pumpSong(tester, learningSong(id: 179));
      expect(find.byKey(_playKey), findsNothing);
      await _pumpSong(tester, testSong(3, 'Charlie Song'));
      expect(find.byKey(_playKey), findsNothing);
    });

    testWidgets('the reading pane has Play too', (tester) async {
      await _pumpSong(
        tester,
        _playable(228),
        nav: ReaderNavigation(previous: () {}, next: () {}),
        size: tabletLandscape,
      );
      expect(find.byKey(_playKey), findsOneWidget);
    });
  });

  for (final size in [tabletPortrait, tabletLandscape]) {
    testWidgets(
      'the reading pane bar fits in Tamil at ${size.width.toInt()} wide',
      (tester) async {
        await pumpShell(tester, size, language: 'ta', repo: _PlayableRepo());
        openSong(tester.element(find.byType(MainWrapper)), _playable(228));
        await settleShell(tester);
        expect(find.byKey(_playKey), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  group('Learn tab', () {
    Future<void> openLearn(WidgetTester tester, SongRepository repo) async {
      await pumpShell(tester, phonePortrait, repo: repo);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(MainWrapper)),
      )!;
      await tester.tap(find.text(l10n.learn).last);
      await settleShell(tester);
    }

    testWidgets('a quick round is there with nothing learned yet', (
      tester,
    ) async {
      await openLearn(tester, _PlayableRepo());
      final card = find.byKey(const ValueKey('learn_quick_round'));
      expect(card, findsOneWidget);

      await tester.ensureVisible(card);
      await tester.tap(card);
      await settleShell(tester);
      final play = tester.widget<PlayScreen>(find.byType(PlayScreen));
      expect(play.questions.length, 10);
      expect(play.songTitles, isNotEmpty);

      // A missed song opens its own round on top.
      play.onPlaySong!(play.questions.first.songId);
      await settleShell(tester);
      expect(find.byType(PlayScreen, skipOffstage: false), findsNWidgets(2));
    });

    testWidgets('a quick round follows the lyrics language', (tester) async {
      await openLearn(tester, _EnglishRepo());
      await tester
          .element(find.byType(MainWrapper))
          .read<LyricsLanguageProvider>()
          .setLyricsLanguage(LyricsLanguage.english);
      await settleShell(tester);
      final card = find.byKey(const ValueKey('learn_quick_round'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await settleShell(tester);
      final play = tester.widget<PlayScreen>(find.byType(PlayScreen));
      for (final round in [play.questions, play.newRound()]) {
        expect(round, isNotEmpty);
        for (final q in round) {
          final line = switch (q) {
            NextLineQuestion() => q.prompt,
            OrderQuestion() => q.answer.first,
            MissingWordQuestion() => q.fullLine,
            MeaningQuestion() => q.phrase,
          };
          expect(line, startsWith('song ${q.songId}'));
        }
      }
    });

    testWidgets('with no playable songs it says so instead of failing', (
      tester,
    ) async {
      await openLearn(tester, FakeSongRepo());
      final card = find.byKey(const ValueKey('learn_quick_round'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await settleShell(tester);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PlayScreen)),
      )!;
      expect(find.text(l10n.playNoQuestions), findsOneWidget);
    });

    testWidgets('a database error still opens a round that says so', (
      tester,
    ) async {
      await openLearn(tester, _BrokenRepo());
      final card = find.byKey(const ValueKey('learn_quick_round'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await settleShell(tester);
      expect(tester.takeException(), isNull);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PlayScreen)),
      )!;
      expect(find.text(l10n.playNoQuestions), findsOneWidget);
    });

    testWidgets('a quick second tap opens one round, not two', (tester) async {
      await openLearn(tester, _SlowRepo());
      final card = find.byKey(const ValueKey('learn_quick_round'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pump();
      await tester.tap(card);
      await settleShell(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await settleShell(tester);
      expect(find.byType(PlayScreen, skipOffstage: false), findsOneWidget);
    });
  });
}
