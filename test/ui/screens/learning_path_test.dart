import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/services/learning_path_service.dart';
import 'package:thiruppugazh/ui/screens/learning_path_screen.dart';
import 'package:thiruppugazh/ui/screens/learning_session_screen.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/play_screen.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';
import 'package:thiruppugazh/ui/widgets/progress_ring.dart';
import 'package:thiruppugazh/ui/widgets/raised_tile.dart';

import '../../support/fake_learning_path.dart';
import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';
import '../../support/shell_harness.dart';

/// Answers in reverse, as a database may: the level's own order must win.
class _Repo extends FakeSongRepo {
  bool broken = false;

  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => broken
      ? throw StateError('locked')
      : [for (final id in ids.reversed) learningSong(id: id)];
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

  Finder hereIn(WidgetTester tester, int level) => find.descendant(
    of: find.byKey(ValueKey('learn_level_$level')),
    matching: find.text(l10n(tester).learnPathHere),
  );

  Future<void> openPath(
    WidgetTester tester, {
    String language = 'en',
    Size size = phonePortrait,
    LearningPathService? service,
    FakeLearningStore? store,
    _Repo? repo,
  }) async {
    await pumpShell(
      tester,
      size,
      repo: repo ?? _Repo(),
      language: language,
      learningPath: service,
      learningStore: store,
    );
    await tester.tap(find.text(l10n(tester).learn).last);
    await settleShell(tester);
    await tapKey(tester, 'learn_path');
  }

  testWidgets('a next song that fails to load can be tried again', (
    tester,
  ) async {
    final repo = _Repo();
    await pumpShell(tester, phonePortrait, repo: repo);
    repo.broken = true;
    await tester.tap(find.text(l10n(tester).learn).last);
    await settleShell(tester);
    await tapKey(tester, 'learn_path');
    bool enabled() =>
        tester
            .widget<RaisedAction>(
              find.byKey(const ValueKey('learn_path_practise')),
            )
            .onTap !=
        null;
    expect(enabled(), isFalse);
    repo.broken = false;
    await tapKey(tester, 'learn_path_retry');
    expect(enabled(), isTrue);
    expect(find.byKey(const ValueKey('learn_path_retry')), findsNothing);
  });

  testWidgets('each level is listed with its number and name', (tester) async {
    await openPath(tester);
    final strings = l10n(tester);
    expect(find.byType(LearningPathScreen), findsOneWidget);
    for (var n = 1; n <= 3; n++) {
      expect(find.text(strings.learnLevel(n)), findsOneWidget);
    }
    // "Part n" only where a group has more than one level.
    expect(find.text(strings.learnGroupVinayagar), findsOneWidget);
    for (var part = 1; part <= 2; part++) {
      final name = strings.learnGroupPart(strings.learnGroupPothu, part);
      expect(find.text(name), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('learn_level_4')), findsNothing);
  });

  testWidgets(
    'a level shows its size, then quiet counts once a song is begun',
    (tester) async {
      await openPath(tester);
      final strings = l10n(tester);
      // Nothing begun: names only, no counts.
      expect(find.text(strings.learnLevel(1)), findsOneWidget);
      expect(find.textContaining('by heart'), findsNothing);

      await tapKey(tester, 'learn_level_1');
      await tapKey(tester, 'learn_level_practise_1');
      await tapKey(tester, 'learn_save');
      await tester.pageBack();
      await settleShell(tester);
      expect(
        find.textContaining('0 of 2 by heart · 1 learning'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check), findsNothing);
    },
  );

  testWidgets('the Learn card says how many songs are by heart once begun', (
    tester,
  ) async {
    await pumpShell(tester, phonePortrait, repo: _Repo());
    await tester.tap(find.text(l10n(tester).learn).last);
    await settleShell(tester);
    final ring = find.descendant(
      of: find.byKey(const ValueKey('learn_path')),
      matching: find.byType(ProgressRing),
    );
    expect(find.textContaining('songs by heart'), findsNothing);
    expect(ring, findsNothing);
    await tapKey(tester, 'learn_path');
    await tapKey(tester, 'learn_level_1');
    await tapKey(tester, 'learn_level_practise_1');
    await tapKey(tester, 'learn_save');
    await tester.pageBack();
    await settleShell(tester);
    await tester.pageBack();
    await settleShell(tester);
    expect(find.textContaining('0 of 5 songs by heart'), findsOneWidget);
    expect(ring, findsOneWidget);
  });

  String nextBody(AppLocalizations strings, String title) =>
      strings.learnPathNextBody(1, strings.learnGroupVinayagar, title);

  testWidgets('Practise asks the verses of a new song and starts at once', (
    tester,
  ) async {
    await openPath(tester);
    final strings = l10n(tester);
    expect(find.text(strings.learnPathContinue), findsOneWidget);
    expect(find.text(nextBody(strings, 'பாடல் 1')), findsOneWidget);
    await tapKey(tester, 'learn_path_practise');
    await tapKey(tester, 'learn_practise_now');
    expect(find.byType(LearningSessionScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('learn_verse')), findsOneWidget);
  });

  testWidgets('Continue stays on a song until its verses are started', (
    tester,
  ) async {
    await openPath(tester);
    final strings = l10n(tester);
    await tapKey(tester, 'learn_path_practise');
    await tapKey(tester, 'learn_save');
    final learning = tester
        .element(find.byType(LearningPathScreen))
        .read<LearningProvider>();
    expect(find.text(nextBody(strings, 'பாடல் 1')), findsOneWidget);
    for (var v = 0; v < 8; v++) {
      await learning.saveNewVerse(1, v);
    }
    await settleShell(tester);
    // Nothing waits: the next song is offered at once.
    expect(find.text(nextBody(strings, 'பாடல் 2')), findsOneWidget);
  });

  testWidgets('a level song already added opens the ways to practise it', (
    tester,
  ) async {
    await openPath(tester);
    await tapKey(tester, 'learn_level_1');
    await tapKey(tester, 'learn_level_practise_1');
    await tapKey(tester, 'learn_save');
    await tapKey(tester, 'learn_level_practise_1');
    expect(find.byKey(const ValueKey('practise_verses')), findsOneWidget);
  });

  testWidgets('the Continue card fits a narrow phone in Tamil', (tester) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    await tapKey(tester, 'learn_path_practise');
    expect(tester.takeException(), isNull);
  });

  testWidgets('one level says you are here', (tester) async {
    await openPath(tester);
    expect(find.text(l10n(tester).learnPathHere), findsOneWidget);
    expect(hereIn(tester, 1), findsOneWidget);
  });

  Mascot faceOn(WidgetTester tester, Type screen) => tester
      .widget<MascotFace>(
        find.descendant(
          of: find.byType(screen),
          matching: find.byType(MascotFace),
        ),
      )
      .face;

  testWidgets('a tap on a level song opens it to read', (tester) async {
    await openPath(tester);
    await tapKey(tester, 'learn_level_1');
    await tapKey(tester, 'learn_level_song_1');
    expect(find.byType(SongDetailScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('learn_save')), findsNothing);
  });

  testWidgets('the Continue card can read the song too', (tester) async {
    await openPath(tester);
    await tapKey(tester, 'learn_path_read');
    expect(find.byType(SongDetailScreen), findsOneWidget);
  });

  testWidgets('a level fits a narrow phone in Tamil once songs are added', (
    tester,
  ) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    await tapKey(tester, 'learn_level_1');
    await tapKey(tester, 'learn_level_practise_1');
    await tapKey(tester, 'learn_save');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the first visit greets, until a song is begun', (tester) async {
    await openPath(tester);
    final intro = find.text(l10n(tester).learnPathIntro(3));
    expect(intro, findsOneWidget);
    expect(faceOn(tester, LearningPathScreen), Mascot.singing);
    await tapKey(tester, 'learn_path_practise');
    await tapKey(tester, 'learn_save');
    expect(intro, findsNothing);
    expect(find.byType(MascotFace), findsNothing);
  });

  testWidgets('the first visit fits a narrow phone in Tamil', (tester) async {
    await openPath(tester, language: 'ta', size: const Size(320, 640));
    expect(find.text(l10n(tester).learnPathIntro(3)), findsOneWidget);
    expect(tester.takeException(), isNull);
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
      expect(find.byIcon(Icons.check), findsOneWidget);
      // The path has moved on to the next level.
      expect(hereIn(tester, 2), findsOneWidget);
      expect(find.textContaining('2 of 2 by heart'), findsOneWidget);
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
    await tapKey(tester, 'learn_level_practise_1');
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
    // The level, then the song the question is from.
    expect(
      find.textContaining('${l10n(tester).learnLevel(1)} · '),
      findsOneWidget,
    );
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

    await tapKey(tester, 'learn_level_practise_5');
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
