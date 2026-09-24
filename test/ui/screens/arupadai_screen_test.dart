import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/arupadai.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/practice_provider.dart';
import 'package:thiruppugazh/ui/screens/arupadai_screen.dart';
import 'package:thiruppugazh/ui/screens/temple_songs_screen.dart';

/// [ArupadaiPanelGrid] is rendered directly here (rather than through
/// [ArupadaiScreen]) with an injected progress map so these tests don't
/// need a real database -- see the class doc on [ArupadaiPanelGrid] for
/// why it's factored out.
Widget _wrapped(Map<String, int> progress) {
  return ChangeNotifierProvider<LyricsLanguageProvider>(
    create: (_) => LyricsLanguageProvider(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: ArupadaiPanelGrid(progress: progress)),
    ),
  );
}

/// A [PracticeProvider] whose [completedCount] the test sets directly --
/// [refresh] is a no-op, so no database is ever touched.
class _FakePracticeProvider extends PracticeProvider {
  int _count = 0;

  @override
  int get completedCount => _count;

  @override
  Future<void> refresh() async {}

  void completeOneMore() {
    _count++;
    notifyListeners();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// The grid's three rows don't all fit the default 600-logical-pixel
  /// test surface, and `GridView.builder` only builds what's visible --
  /// widen the surface so all six panels are built and findable without
  /// scrolling.
  Future<void> useTallSurface(WidgetTester tester) async {
    final originalSize = tester.view.physicalSize;
    final originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalRatio;
    });
  }

  Map<String, int> buildProgress() {
    final progress = {for (final abode in Arupadai.abodes) abode.tamilName: 0};
    // Partial progress on the first abode, full progress on the third,
    // the rest left at 0 (unvisited) -- exercises all three panel states.
    progress[Arupadai.abodes[0].tamilName] = 3;
    progress[Arupadai.abodes[2].tamilName] = Arupadai.abodes[2].songCount;
    return progress;
  }

  testWidgets('renders all six abodes with the real n/total counts', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(_wrapped(buildProgress()));
    await tester.pumpAndSettle();

    // Six panels, one per abode, default (Tamil) language.
    for (final abode in Arupadai.abodes) {
      expect(find.text(abode.tamilName), findsOneWidget);
    }

    // n / total uses the real Arupadai constants, not a hardcoded second
    // copy of the six song counts.
    expect(find.text('3 / ${Arupadai.abodes[0].songCount}'), findsOneWidget);
    expect(find.text('0 / ${Arupadai.abodes[1].songCount}'), findsOneWidget);
    expect(
      find.text(
        '${Arupadai.abodes[2].songCount} / ${Arupadai.abodes[2].songCount}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('switches to romanized names when lyrics language is English', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(_wrapped(buildProgress()));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ArupadaiPanelGrid));
    await Provider.of<LyricsLanguageProvider>(
      context,
      listen: false,
    ).setLyricsLanguage(LyricsLanguage.english);
    await tester.pumpAndSettle();

    for (final abode in Arupadai.abodes) {
      expect(find.text(abode.romanizedName), findsOneWidget);
      expect(find.text(abode.tamilName), findsNothing);
    }
  });

  testWidgets('tapping a panel opens TempleSongsScreen for that abode', (
    tester,
  ) async {
    await useTallSurface(tester);
    await tester.pumpWidget(_wrapped(buildProgress()));
    await tester.pumpAndSettle();

    final targetAbode = Arupadai.abodes[2];
    await tester.tap(find.text(targetAbode.tamilName));
    await tester.pumpAndSettle();

    final screen = tester.widget<TempleSongsScreen>(
      find.byType(TempleSongsScreen),
    );
    expect(screen.templeName, targetAbode.tamilName);
    expect(screen.templeDisplayName, targetAbode.tamilName);
  });

  testWidgets('full ArupadaiScreen: rings reload when completedCount changes '
      'while the screen stays open, without a remount (I1)', (tester) async {
    await useTallSurface(tester);
    final practice = _FakePracticeProvider();
    final firstAbode = Arupadai.abodes[0];
    var progress = buildProgress();
    var loads = 0;
    Future<Map<String, int>> load() async {
      loads++;
      return Map.of(progress);
    }

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
          ChangeNotifierProvider<PracticeProvider>.value(value: practice),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArupadaiScreen(loadProgress: load),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 / ${firstAbode.songCount}'), findsOneWidget);
    final stateBefore = tester.state(find.byType(ArupadaiScreen));
    final loadsBefore = loads;

    // The devotee opens this abode from its panel, finishes a song, and
    // comes back -- this route was never popped, so it never remounts.
    progress = {...progress, firstAbode.tamilName: 4};
    practice.completeOneMore();
    await tester.pumpAndSettle();

    expect(find.text('4 / ${firstAbode.songCount}'), findsOneWidget);
    expect(find.text('3 / ${firstAbode.songCount}'), findsNothing);
    expect(loads, loadsBefore + 1);
    expect(
      identical(tester.state(find.byType(ArupadaiScreen)), stateBefore),
      isTrue,
    );
  });
}
