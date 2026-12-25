import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/models/search_filter.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/ui/screens/choose_song_screen.dart';
import 'package:thiruppugazh/ui/screens/learn_screen.dart';
import 'package:thiruppugazh/ui/screens/learning_songs_screen.dart';
import 'package:thiruppugazh/ui/screens/learning_session_screen.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/temples_screen.dart';
import 'package:thiruppugazh/ui/widgets/adaptive_layout.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';
import 'package:thiruppugazh/ui/widgets/progress_ring.dart';
import 'package:thiruppugazh/ui/widgets/raised_tile.dart';
import 'package:thiruppugazh/utils/learning_verses.dart';
import 'package:thiruppugazh/utils/verse_fingerprint.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';
import '../../support/shell_harness.dart';

class _SlowStore extends FakeLearningStore {
  final Completer<void> gate = Completer<void>();
  bool failSave = false;

  @override
  Future<void> addSong(LearningSong song) async {
    await gate.future;
    return super.addSong(song);
  }

  @override
  Future<void> saveVerse(VerseProgress p) async {
    if (failSave) throw StateError('disk full');
    return super.saveVerse(p);
  }
}

/// One Tamil song of eight two-line verses.
class _Repo extends FakeSongRepo {
  final Song song = learningSong(
    lyrics: [for (var i = 1; i <= 16; i++) 'வரி ${'அ' * i}'],
  );

  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    if (ids.contains(1)) song,
  ];

  @override
  Future<List<Song>> searchSongsWithFilter(SearchFilter filter) async => [song];
}

void main() {
  AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(
    tester.element(find.byType(MainWrapper, skipOffstage: false)),
  )!;

  LearningProvider provider(WidgetTester tester) =>
      Provider.of<LearningProvider>(
        tester.element(find.byType(MainWrapper, skipOffstage: false)),
        listen: false,
      );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settleShell(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) =>
      tap(tester, find.byKey(ValueKey(key)));

  Mascot doneFace(WidgetTester tester) => tester
      .widget<MascotFace>(
        find.descendant(
          of: find.byType(LearningSessionScreen),
          matching: find.byType(MascotFace),
        ),
      )
      .face;

  Future<void> openLearn(
    WidgetTester tester, {
    Size size = phonePortrait,
    String language = 'en',
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    await pumpShell(
      tester,
      size,
      repo: _Repo(),
      language: language,
      themeMode: themeMode,
    );
    await tap(tester, find.text(l10n(tester).learn).last);
  }

  Future<void> addSong(WidgetTester tester) async {
    await tapKey(tester, 'learn_add_first');
    await tester.enterText(find.byType(TextField), 'song');
    await tester.pump(const Duration(seconds: 1));
    await settleShell(tester);
    await tap(tester, find.text('பாடல் 1').last);
    await tapKey(tester, 'learn_save');
  }

  testWidgets('add a song and learn its first two verses', (tester) async {
    await openLearn(tester);
    await addSong(tester);
    final strings = l10n(tester);
    expect(find.text(strings.learnTodayPlan(0, 2)), findsOneWidget);

    await tapKey(tester, 'learn_start');
    expect(find.byType(LearningSessionScreen), findsOneWidget);
    for (var verse = 0; verse < 2; verse++) {
      // Read, then with hints, then from the cue: hidden until Show.
      expect(find.byKey(const ValueKey('learn_verse')), findsOneWidget);
      await tapKey(tester, 'learn_next');
      expect(find.byKey(const ValueKey('learn_verse')), findsNothing);
      await tapKey(tester, 'learn_next');
      expect(find.byKey(const ValueKey('learn_verse')), findsNothing);
      await tapKey(tester, 'learn_show');
      expect(provider(tester).entryFor(1)!.started, verse);
      await tapKey(tester, 'learn_good');
    }
    expect(find.text(strings.learnSummary(0, 2)), findsOneWidget);
    // An ordinary day: he sits in prayer.
    expect(doneFace(tester), Mascot.meditating);
    await tapKey(tester, 'learn_done');
    expect(find.text(strings.learnReviewDone), findsOneWidget);
  });

  testWidgets('a new verse says which of its three steps it is at', (
    tester,
  ) async {
    await openLearn(tester);
    await addSong(tester);
    await tapKey(tester, 'learn_start');
    final strings = l10n(tester);
    void at(String step) {
      for (final s in [
        strings.learnRead,
        strings.learnStepHints,
        strings.learnStepRecall,
      ]) {
        expect(
          tester.widget<Text>(find.text(s)).style!.fontWeight ==
              FontWeight.bold,
          s == step,
          reason: s,
        );
      }
    }

    at(strings.learnRead);
    await tapKey(tester, 'learn_next');
    at(strings.learnStepHints);
    await tapKey(tester, 'learn_next');
    at(strings.learnStepRecall);
  });

  Future<FakeLearningStore> readyToRecite(
    WidgetTester tester, {
    FakeLearningStore? store,
  }) async {
    store ??= FakeLearningStore();
    await store.addSong(LearningSong(songId: 1, addedAt: DateTime(2026)));
    final verses = learningVerses(_Repo().song);
    expect(verses, hasLength(8));
    for (var v = 0; v < verses.length; v++) {
      await store.saveVerse(
        VerseProgress(
          songId: 1,
          verseIndex: v,
          verseHash: verseFingerprint(verses[v]),
          box: 4,
          dueOn: '2099-01-01',
          introducedAt: DateTime(2026),
          lastReviewedAt: DateTime(2026, 1, 1),
          reviews: 3,
        ),
      );
    }
    await pumpShell(tester, phonePortrait, repo: _Repo(), learningStore: store);
    await tap(tester, find.text(l10n(tester).learn).last);
    await tapKey(tester, 'learn_start');
    return store;
  }

  testWidgets('reciting the whole song makes it by heart', (tester) async {
    final store = await readyToRecite(tester);
    final strings = l10n(tester);
    expect(find.text(strings.learnReciteAll), findsOneWidget);
    expect(find.byKey(const ValueKey('learn_recite_verse_0')), findsNothing);
    await tapKey(tester, 'learn_show');
    expect(find.byKey(const ValueKey('learn_recite_verse_7')), findsOneWidget);
    expect(store.learned, isEmpty);
    await tapKey(tester, 'learn_good');
    expect(find.text(strings.learnNowByHeart(1)), findsOneWidget);
    expect(store.recited[1]!.box, 4);
    expect(doneFace(tester), Mascot.arogara);
  });

  testWidgets('the end of a session says when a level is complete', (
    tester,
  ) async {
    // Level 1 of the test path is songs 1 and 2; the second is already known.
    final store = FakeLearningStore();
    await store.saveMark(
      const LearnedMark(
        songId: 2,
        firstVerse: 0,
        lastVerse: 7,
        reachedOn: '2026-01-01',
      ),
    );
    await readyToRecite(tester, store: store);
    expect(find.text(l10n(tester).learnLevelComplete(1)), findsNothing);
    await tapKey(tester, 'learn_show');
    await tapKey(tester, 'learn_good');
    expect(find.text(l10n(tester).learnLevelComplete(1)), findsOneWidget);
    expect(find.text(l10n(tester).learnLevelComplete(2)), findsNothing);
    expect(doneFace(tester), Mascot.fan);
  });

  testWidgets('a verse tapped as stumbled is due again', (tester) async {
    final store = await readyToRecite(tester);
    await tapKey(tester, 'learn_show');
    await tapKey(tester, 'learn_recite_verse_2');
    await tapKey(tester, 'learn_hard');
    expect(store.rows[(1, 2)]!.box, 2);
    expect(store.rows[(1, 3)]!.box, 4);
    expect(store.recited[1]!.passedOn, isNull);
    expect(store.learned, isEmpty);
  });

  testWidgets('a verse rated Again comes back once, unsaved', (tester) async {
    final store = FakeLearningStore();
    await store.addSong(
      LearningSong(songId: 1, addedAt: DateTime(2026), lastVerse: 0),
    );
    await store.saveVerse(
      VerseProgress(
        songId: 1,
        verseIndex: 0,
        verseHash: verseFingerprint(learningVerses(_Repo().song).first),
        box: 3,
        dueOn: '2026-01-01',
        introducedAt: DateTime(2026),
      ),
    );
    await pumpShell(tester, phonePortrait, repo: _Repo(), learningStore: store);
    await tap(tester, find.text(l10n(tester).learn).last);
    await tapKey(tester, 'learn_start');

    await tapKey(tester, 'learn_show');
    await tapKey(tester, 'learn_again');
    expect(store.rows[(1, 0)]!.box, 1);

    // It returns with the first letters showing; this answer is practice.
    await tapKey(tester, 'learn_show');
    await tapKey(tester, 'learn_good');
    expect(store.rows[(1, 0)]!.box, 1);
    expect(find.text(l10n(tester).learnSummary(1, 0)), findsOneWidget);
  });

  testWidgets('the ring of a song fills with its verses by heart', (
    tester,
  ) async {
    final store = FakeLearningStore();
    await store.addSong(LearningSong(songId: 1, addedAt: DateTime(2026)));
    final verses = learningVerses(_Repo().song);
    for (var v = 0; v < 2; v++) {
      await store.saveVerse(
        VerseProgress(
          songId: 1,
          verseIndex: v,
          verseHash: verseFingerprint(verses[v]),
          box: 4,
          dueOn: '2099-01-01',
          introducedAt: DateTime(2026),
        ),
      );
    }
    await pumpShell(
      tester,
      const Size(320, 640),
      repo: _Repo(),
      learningStore: store,
      language: 'ta',
    );
    await tap(tester, find.text(l10n(tester).learn).last);
    await tapKey(tester, 'learn_my_songs');
    expect(find.text(l10n(tester).learnProgress(2, 8, 2)), findsOneWidget);
    expect(tester.widget<ProgressRing>(find.byType(ProgressRing)).value, 0.25);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a song can be paused and removed', (tester) async {
    await openLearn(tester);
    await addSong(tester);
    final strings = l10n(tester);

    await tapKey(tester, 'learn_my_songs');
    expect(find.byType(LearningSongsScreen), findsOneWidget);
    await tapKey(tester, 'learn_song_1');
    await tapKey(tester, 'learn_option_pause');
    expect(find.textContaining(strings.learnPaused), findsOneWidget);
    await tester.pageBack();
    await settleShell(tester);
    expect(find.text(strings.learnAllPaused), findsOneWidget);

    await tapKey(tester, 'learn_my_songs');
    await tapKey(tester, 'learn_song_1');
    await tapKey(tester, 'learn_option_remove');
    await tapKey(tester, 'confirm_dialog_action');
    expect(find.text(strings.learnEmpty), findsOneWidget);
    expect(find.byKey(const ValueKey('learn_add_song')), findsOneWidget);
    await tester.pageBack();
    await settleShell(tester);
    expect(find.text(strings.learnEmpty), findsOneWidget);
    expect(find.text(strings.learnChooseSong), findsOneWidget);
  });

  testWidgets('Learn shows practice, songs, prayers, then the quick round', (
    tester,
  ) async {
    await openLearn(tester);
    await addSong(tester);
    double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    expect(top('learn_start'), lessThan(top('learn_my_songs')));
    expect(top('learn_my_songs'), lessThan(top('learn_all_prayers')));
    expect(top('learn_all_prayers'), lessThan(top('learn_quick_round')));
    expect(find.text(l10n(tester).learnSongsCount(1)), findsOneWidget);
    expect(find.byKey(const ValueKey('learn_song_1')), findsNothing);
    expect(find.byKey(const ValueKey('learn_new_per_day')), findsNothing);
  });

  testWidgets('the learning path is the last card, with no subtext', (
    tester,
  ) async {
    await openLearn(tester);
    final strings = l10n(tester);
    double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    expect(top('learn_quick_round'), lessThan(top('learn_path')));

    final path = tester.widget<RaisedRow>(
      find.byKey(const ValueKey('learn_path')),
    );
    expect(path.onTap, isNotNull);
    expect(path.subtitle, isNull);
    expect(find.text(strings.learnPath), findsOneWidget);
  });

  testWidgets('with no songs the card chooses one', (tester) async {
    await openLearn(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('learn_my_songs')),
        matching: find.text(l10n(tester).learnChooseSong),
      ),
      findsOneWidget,
    );
    await tapKey(tester, 'learn_my_songs');
    expect(find.byType(ChooseSongScreen), findsOneWidget);
  });

  testWidgets('new verses a day is in the settings sheet', (tester) async {
    await openLearn(tester);
    await tapKey(tester, 'learn_settings');
    await tap(
      tester,
      find.descendant(
        of: find.byKey(const ValueKey('learn_new_per_day')),
        matching: find.text('3'),
      ),
    );
    expect(provider(tester).newVersesPerDay, 3);
    await tester.tapAt(const Offset(10, 10));
    await settleShell(tester);
    expect(find.byKey(const ValueKey('learn_new_per_day')), findsNothing);
  });

  testWidgets('the practice reminder is in the settings sheet', (tester) async {
    await openLearn(tester);
    await tapKey(tester, 'learn_settings');
    expect(
      find.byKey(const ValueKey('practice_reminder_switch')),
      findsOneWidget,
    );
    expect(find.text(l10n(tester).practiceReminder), findsOneWidget);
  });

  testWidgets('the last card scrolls clear of the settings button', (
    tester,
  ) async {
    await openLearn(tester, size: const Size(320, 640), language: 'ta');
    await addSong(tester);
    final card = find.byKey(const ValueKey('learn_quick_round'));
    await tester.ensureVisible(card);
    await tester.pump();
    final fab = tester.getRect(find.byKey(const ValueKey('learn_settings')));
    // Scrolled to the end, the card sits above the button.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await settleShell(tester);
    expect(tester.getRect(card).bottom, lessThan(fab.top));
    expect(tester.takeException(), isNull);
  });

  for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Tamil fits a small phone, $mode', (tester) async {
      await openLearn(
        tester,
        size: const Size(320, 640),
        language: 'ta',
        themeMode: mode,
      );
      await addSong(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'learn_start');
      for (final key in ['learn_next', 'learn_next', 'learn_show']) {
        await tapKey(tester, key);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('a sideways tablet keeps the Learn tab in its column', (
    tester,
  ) async {
    await openLearn(tester, size: tabletLandscape);
    expect(find.byType(LearnScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a song can be added from its own page', (tester) async {
    await pumpShell(tester, phonePortrait, repo: _Repo(), lastSongId: 1);
    final strings = l10n(tester);
    openSong(tester.element(find.byType(MainWrapper)), _Repo().song);
    await settleShell(tester);

    await tapKey(tester, 'song_learn_button');
    await tapKey(tester, 'learn_save');
    expect(find.text(strings.learnAdded), findsOneWidget);
    final button = tester.widget<IconButton>(
      find.byKey(const ValueKey('song_learn_button')),
    );
    expect(button.isSelected, isTrue);
    expect(provider(tester).entryFor(1), isNotNull);
  });

  testWidgets('closing the sheet while it saves keeps the song page', (
    tester,
  ) async {
    final store = _SlowStore();
    await pumpShell(tester, phonePortrait, repo: _Repo(), learningStore: store);
    openSong(tester.element(find.byType(MainWrapper)), _Repo().song);
    await settleShell(tester);
    await tapKey(tester, 'song_learn_button');
    await tapKey(tester, 'learn_save');
    await tester.binding.handlePopRoute();
    await settleShell(tester);
    store.gate.complete();
    await settleShell(tester);
    expect(find.byKey(const ValueKey('song_learn_button')), findsOneWidget);
  });

  testWidgets('a rating that cannot be saved can be tried again', (
    tester,
  ) async {
    final store = _SlowStore()..gate.complete();
    await pumpShell(tester, phonePortrait, repo: _Repo(), learningStore: store);
    await tap(tester, find.text(l10n(tester).learn).last);
    await addSong(tester);
    await tapKey(tester, 'learn_start');
    await tapKey(tester, 'learn_next');
    await tapKey(tester, 'learn_next');
    await tapKey(tester, 'learn_show');
    final strings = l10n(tester);

    store.failSave = true;
    await tapKey(tester, 'learn_good');
    expect(find.text(strings.learnSaveFailed), findsOneWidget);

    store.failSave = false;
    await tapKey(tester, 'learn_good');
    expect(store.rows.length, 1);
  });

  testWidgets('a search with no match says so', (tester) async {
    await openLearn(tester);
    await tapKey(tester, 'learn_add_first');
    expect(find.text(l10n(tester).startTypingToSearch), findsOneWidget);
  });

  testWidgets('Temples opens from Home', (tester) async {
    await pumpShell(tester, phonePortrait);
    await tapKey(tester, 'home_temples');
    expect(find.byType(TemplesScreen), findsOneWidget);
  });

  Future<void> rateRecall(WidgetTester tester, String rating) async {
    await tapKey(tester, 'learn_show');
    await tapKey(tester, rating);
  }

  testWidgets('after the review, a song can still be practised and repeated', (
    tester,
  ) async {
    await openLearn(tester);
    await addSong(tester);
    final learning = provider(tester);
    await learning.saveNewVerse(1, 0);
    await learning.saveNewVerse(1, 1);
    await settleShell(tester);
    expect(find.text(l10n(tester).learnReviewDone), findsOneWidget);

    await tapKey(tester, 'learn_practise_more');
    await tapKey(tester, 'learn_practise_1');
    // Just the first two verses.
    await tap(tester, find.text('8').last);
    await tap(tester, find.text('2').last);
    await tapKey(tester, 'practise_verses');
    final strings = l10n(tester);

    await rateRecall(tester, 'learn_again');
    await rateRecall(tester, 'learn_good');
    // The missed verse comes back in the same round.
    await rateRecall(tester, 'learn_good');
    expect(find.text(strings.learnRoundDone), findsOneWidget);
    expect(find.text(strings.learnRoundSummary(2)), findsOneWidget);
    expect(find.text(strings.learnToGoOver(1)), findsOneWidget);

    await tapKey(tester, 'practise_missed');
    await rateRecall(tester, 'learn_good');
    expect(find.text(strings.learnRoundSummary(1)), findsOneWidget);

    await tapKey(tester, 'practise_again');
    await rateRecall(tester, 'learn_good');
    await rateRecall(tester, 'learn_good');
    await tapKey(tester, 'practise_recite');
    await rateRecall(tester, 'learn_good');
    expect(find.text(strings.learnRecitedClean), findsOneWidget);
    // Nothing moved later for all that practice.
    expect(learning.entryFor(1)!.state.progress.map((p) => p.box), [1, 1]);
  });

  testWidgets('the whole song waits until every verse is learned', (
    tester,
  ) async {
    await openLearn(tester);
    await addSong(tester);
    await tapKey(tester, 'learn_my_songs');
    await tapKey(tester, 'learn_practise_1');
    expect(find.text(l10n(tester).learnPractiseWholeHint), findsOneWidget);
    expect(find.byKey(const ValueKey('practise_newVerses')), findsOneWidget);
  });

  testWidgets('new verses can be left out of the daily review', (tester) async {
    await openLearn(tester);
    await addSong(tester);
    await tapKey(tester, 'learn_settings');
    await tapKey(tester, 'learn_daily_new');
    expect(find.byKey(const ValueKey('learn_new_per_day')), findsNothing);
    expect(provider(tester).plan().cards, isEmpty);
  });

  testWidgets('practice fits a narrow phone in Tamil, dark', (tester) async {
    await openLearn(
      tester,
      size: const Size(320, 640),
      language: 'ta',
      themeMode: ThemeMode.dark,
    );
    await addSong(tester);
    await tapKey(tester, 'learn_my_songs');
    await tapKey(tester, 'learn_practise_1');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'practise_newVerses');
    for (var v = 0; v < 8; v++) {
      await tapKey(tester, 'learn_next');
      await tapKey(tester, 'learn_next');
      await rateRecall(tester, 'learn_good');
      expect(tester.takeException(), isNull);
    }
    expect(find.byKey(const ValueKey('practise_again')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
