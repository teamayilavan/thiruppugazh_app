import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/services/learning_path_service.dart';
import 'package:thiruppugazh/ui/screens/learning_path_screen.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/play_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';

import '../../support/fake_learning_path.dart';
import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';
import '../../support/shell_harness.dart';

/// Answers in reverse, as a database may: the level's own order must win.
class _Repo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids.reversed) learningSong(id: id),
  ];
}

void main() {
  AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(
    tester.element(find.byType(MainWrapper, skipOffstage: false)),
  )!;

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settleShell(tester);
  }

  Future<void> openPath(
    WidgetTester tester, {
    String language = 'en',
    Size size = phonePortrait,
    LearningPathService? service,
    FakeLearningStore? store,
  }) async {
    await pumpShell(
      tester,
      size,
      repo: _Repo(),
      language: language,
      learningPath: service,
      learningStore: store,
    );
    await tester.tap(find.text(l10n(tester).learn).last);
    await settleShell(tester);
    await tapKey(tester, 'learn_path');
  }

  testWidgets('the levels are listed as numbers only', (tester) async {
    await openPath(tester);
    final strings = l10n(tester);
    expect(find.byType(LearningPathScreen), findsOneWidget);
    for (var n = 1; n <= 3; n++) {
      final tile = tester.widget<ListTile>(
        find.byKey(ValueKey('learn_level_$n')),
      );
      expect(tile.subtitle, isNull);
      expect(find.text(strings.learnLevel(n)), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('learn_level_4')), findsNothing);
  });

  testWidgets(
    'a level shows its size, then quiet counts once a song is begun',
    (tester) async {
      await openPath(tester);
      final strings = l10n(tester);
      // Nothing begun: numbers only, no counts.
      expect(find.text(strings.learnLevel(1)), findsOneWidget);
      expect(find.textContaining('by heart'), findsNothing);

      await tapKey(tester, 'learn_level_1');
      await tapKey(tester, 'learn_level_song_1');
      await tapKey(tester, 'learn_save');
      await tester.pageBack();
      await settleShell(tester);
      expect(find.text('0 of 2 by heart · 1 learning'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
    },
  );

  testWidgets('the Learn card says how many songs are by heart once begun', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait, repo: _Repo());
    await tester.tap(find.text(l10n(tester).learn).last);
    await settleShell(tester);
    expect(find.textContaining('songs by heart'), findsNothing);
    await tapKey(tester, 'learn_path');
    await tapKey(tester, 'learn_level_1');
    await tapKey(tester, 'learn_level_song_1');
    await tapKey(tester, 'learn_save');
    await tester.pageBack();
    await settleShell(tester);
    await tester.pageBack();
    await settleShell(tester);
    expect(find.text('0 of 5 songs by heart'), findsOneWidget);
  });

  testWidgets('Begin adds the whole next song and Undo takes it back', (
    tester,
  ) async {
    await openPath(tester);
    final strings = l10n(tester);
    expect(find.text(strings.learnPathNext), findsOneWidget);
    expect(find.text('Level 1 · பாடல் 1'), findsOneWidget);
    await tapKey(tester, 'learn_path_begin');
    expect(find.text(strings.learnPathBegun), findsOneWidget);
    // The next step moves on to the following song.
    expect(find.text('Level 1 · பாடல் 2'), findsOneWidget);
    await tester.tap(find.text(strings.learnPathUndo));
    await settleShell(tester);
    expect(find.text('Level 1 · பாடல் 1'), findsOneWidget);
    // And following the path is off again, as before Begin.
    expect(find.text(strings.learnPathFollow), findsOneWidget);
  });

  testWidgets('the next step says current songs come first', (tester) async {
    final store = FakeLearningStore();
    await openPath(tester, store: store);
    final strings = l10n(tester);
    expect(find.text(strings.learnPathWait), findsNothing);
    await tapKey(tester, 'learn_path_begin');
    expect(find.text(strings.learnPathWait), findsOneWidget);
    expect(find.text(strings.learnPathBeginAnyway), findsOneWidget);
    // A paused song is not waiting.
    await tester
        .element(find.byType(LearningPathScreen))
        .read<LearningProvider>()
        .setPaused(1, true);
    await settleShell(tester);
    expect(find.text(strings.learnPathWait), findsNothing);
    expect(find.text(strings.learnPathBegin), findsOneWidget);
  });

  testWidgets('the Learn card waits to point at the next song', (tester) async {
    await openPath(tester);
    final strings = l10n(tester);
    await tapKey(tester, 'learn_path_begin');
    final learning = tester
        .element(find.byType(LearningPathScreen))
        .read<LearningProvider>();
    await tester.pageBack();
    await settleShell(tester);
    final next = find.textContaining(strings.learnPathNextLine(1));
    expect(next, findsNothing);
    for (var v = 0; v < 8; v++) {
      await learning.saveNewVerse(1, v);
    }
    await settleShell(tester);
    expect(next, findsOneWidget);
  });

  testWidgets('a current song waiting fits a narrow phone in Tamil', (
    tester,
  ) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    await tapKey(tester, 'learn_path_begin');
    expect(find.text(l10n(tester).learnPathWait), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Mascot faceOn(WidgetTester tester, Type screen) => tester
      .widget<MascotFace>(
        find.descendant(
          of: find.byType(screen),
          matching: find.byType(MascotFace),
        ),
      )
      .face;

  testWidgets('the first visit greets, until a song is begun', (tester) async {
    await openPath(tester);
    final intro = find.text(l10n(tester).learnPathIntro(3));
    expect(intro, findsOneWidget);
    expect(faceOn(tester, LearningPathScreen), Mascot.singing);
    await tapKey(tester, 'learn_path_begin');
    expect(intro, findsNothing);
    expect(find.byType(MascotFace), findsNothing);
  });

  testWidgets('the first visit fits a narrow phone in Tamil', (tester) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    expect(find.text(l10n(tester).learnPathIntro(3)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Undo goes away by itself', (tester) async {
    await openPath(tester);
    await tapKey(tester, 'learn_path_begin');
    await tester.pump(const Duration(seconds: 7));
    await settleShell(tester);
    expect(find.text(l10n(tester).learnPathUndo), findsNothing);
  });

  testWidgets('Undo never deletes a song that has been practised', (
    tester,
  ) async {
    final store = FakeLearningStore();
    await openPath(tester, store: store);
    await tapKey(tester, 'learn_path_begin');
    await store.saveVerse(
      VerseProgress(
        songId: 1,
        verseIndex: 0,
        verseHash: 'h',
        box: 1,
        dueOn: '2027-01-11',
        introducedAt: DateTime(2027, 1, 10),
      ),
    );
    await tester
        .element(find.byType(LearningPathScreen))
        .read<LearningProvider>()
        .reload();
    await tester.pump();
    await tester.tap(find.text(l10n(tester).learnPathUndo));
    await settleShell(tester);
    expect(store.learning.keys, [1]);
    expect(store.rows, isNotEmpty);
  });

  testWidgets(
    'a finished level is ticked and says so, even if songs were removed',
    (tester) async {
      final store = FakeLearningStore();
      for (final id in [1, 2]) {
        await store.saveMark(
          LearnedMark(
            songId: id,
            firstVerse: 0,
            lastVerse: 7,
            reachedOn: '2027-01-05',
          ),
        );
      }
      await pumpShell(
        tester,
        phonePortrait,
        repo: _Repo(),
        learningStore: store,
      );
      await tester.tap(find.text(l10n(tester).learn).last);
      await settleShell(tester);
      await tapKey(tester, 'learn_path');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('2 of 2 by heart'), findsOneWidget);
      await tapKey(tester, 'learn_level_1');
      expect(
        find.byKey(const ValueKey('learn_level_complete')),
        findsOneWidget,
      );
      expect(find.text(l10n(tester).learnLevelComplete(1)), findsOneWidget);
      // A finished level is where the tail opens.
      expect(faceOn(tester, LearningLevelScreen), Mascot.fan);
    },
  );

  testWidgets('a level offers its quiz once a verse in it is learned', (
    tester,
  ) async {
    final store = FakeLearningStore();
    await openPath(tester, store: store);
    await tapKey(tester, 'learn_level_1');
    expect(find.byKey(const ValueKey('learn_level_quiz')), findsNothing);
    await tapKey(tester, 'learn_level_song_1');
    await tapKey(tester, 'learn_save');
    // Only added so far: there is nothing to ask about.
    expect(find.byKey(const ValueKey('learn_level_quiz')), findsNothing);
    final learning = tester
        .element(find.byType(LearningLevelScreen))
        .read<LearningProvider>();
    await learning.saveNewVerse(1, 0);
    await settleShell(tester);
    await tapKey(tester, 'learn_level_quiz');
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(find.text(l10n(tester).learnLevel(1)), findsOneWidget);
  });

  testWidgets('following can be stopped and started again', (tester) async {
    await openPath(tester);
    final strings = l10n(tester);
    expect(find.text(strings.learnPathFollow), findsOneWidget);
    await tapKey(tester, 'learn_path_begin');
    expect(find.text(strings.learnPathStop), findsOneWidget);
    await tapKey(tester, 'learn_path_follow_toggle');
    expect(find.text(strings.learnPathFollow), findsOneWidget);
  });

  testWidgets('a level lists its songs in order and a tap asks which verses', (
    tester,
  ) async {
    await openPath(tester);
    await tapKey(tester, 'learn_level_3');
    expect(find.byType(LearningLevelScreen), findsOneWidget);
    expect(find.text(l10n(tester).learnLevel(3)), findsOneWidget);
    final five = tester.getTopLeft(
      find.byKey(const ValueKey('learn_level_song_5')),
    );
    final six = tester.getTopLeft(
      find.byKey(const ValueKey('learn_level_song_6')),
    );
    expect(five.dy, lessThan(six.dy));

    await tapKey(tester, 'learn_level_song_5');
    expect(find.byKey(const ValueKey('learn_save')), findsOneWidget);
    await tapKey(tester, 'learn_save');
    // Back on the level, the song shows as added.
    expect(find.byType(LearningLevelScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('learn_level_song_5')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('learn_level_song_6')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsNothing,
    );
  });

  testWidgets('an unreadable path says so and can be retried', (tester) async {
    var fail = true;
    final service = LearningPathService(
      load: () async {
        if (fail) throw StateError('no asset');
        return testLearningPathJson;
      },
    );
    await openPath(tester, service: service);
    expect(find.text(l10n(tester).learnPathLoadFailed), findsOneWidget);
    fail = false;
    await tester.tap(find.byType(ElevatedButton));
    await settleShell(tester);
    expect(find.byKey(const ValueKey('learn_level_1')), findsOneWidget);
  });

  testWidgets('the levels fit a narrow phone in Tamil', (tester) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    expect(find.text(l10n(tester).learnLevel(1)), findsOneWidget);
    await tapKey(tester, 'learn_level_1');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('learn_level_song_1')), findsOneWidget);
  });
}
