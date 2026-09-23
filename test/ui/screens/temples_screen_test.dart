import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/ui/screens/temple_songs_screen.dart';
import 'package:thiruppugazh/ui/screens/temples_screen.dart';

/// [TemplesListView] is rendered directly here (rather than through
/// [TemplesScreen]) with injected temple rows and a progress map, so these
/// tests don't need a real database -- see the class doc on
/// [TemplesListView] for why it's factored out, mirroring
/// `ArupadaiPanelGrid` in `arupadai_screen_test.dart` (Task 4).
Widget _wrapped({
  required List<Map<String, dynamic>> temples,
  required Map<String, int> completedByTemple,
  required bool progressEnabled,
}) {
  return ChangeNotifierProvider<LyricsLanguageProvider>(
    create: (_) => LyricsLanguageProvider(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TemplesListView(
          temples: temples,
          completedByTemple: completedByTemple,
          progressEnabled: progressEnabled,
          scrollController: ScrollController(),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final temples = [
    {
      'name': 'திருப்பரங்குன்றம்',
      'english_name': 'Thiruparankundram',
      'song_count': 10,
    },
    {'name': 'திருச்செந்தூர்', 'english_name': 'Thiruchendur', 'song_count': 8},
  ];

  group('progress layer on', () {
    Map<String, int> progress() => {'திருப்பரங்குன்றம்': 4};

    testWidgets('shows completed / total subtitle and a progress bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapped(
          temples: temples,
          completedByTemple: progress(),
          progressEnabled: true,
        ),
      );
      await tester.pumpAndSettle();

      // Row with progress: real completed count from the injected map.
      expect(find.text('4 / 10'), findsOneWidget);
      // Row missing from the map falls back to 0 completed, not a crash.
      expect(find.text('0 / 8'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
      // No plain trailing count when progress is shown.
      expect(find.text('10'), findsNothing);
      expect(find.text('8'), findsNothing);
    });

    testWidgets('switches to romanized names when lyrics language is English', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapped(
          temples: temples,
          completedByTemple: progress(),
          progressEnabled: true,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(TemplesListView));
      await Provider.of<LyricsLanguageProvider>(
        context,
        listen: false,
      ).setLyricsLanguage(LyricsLanguage.english);
      await tester.pumpAndSettle();

      expect(find.text('Thiruparankundram'), findsOneWidget);
      expect(find.text('Thiruchendur'), findsOneWidget);
      expect(find.text('திருப்பரங்குன்றம்'), findsNothing);
    });

    testWidgets('tapping a row opens TempleSongsScreen for that temple', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapped(
          temples: temples,
          completedByTemple: progress(),
          progressEnabled: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('திருச்செந்தூர்'));
      await tester.pumpAndSettle();

      final screen = tester.widget<TempleSongsScreen>(
        find.byType(TempleSongsScreen),
      );
      expect(screen.templeName, 'திருச்செந்தூர்');
    });
  });

  group('progress layer off (opt-out fallback, rule 7)', () {
    testWidgets('falls back to the plain total count, no subtitle or bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapped(
          temples: temples,
          completedByTemple: {'திருப்பரங்குன்றம்': 4},
          progressEnabled: false,
        ),
      );
      await tester.pumpAndSettle();

      // Plain totals, exactly as before this feature existed.
      expect(find.text('10'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      // No progress text or bar, even though completion data exists.
      expect(find.text('4 / 10'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });
}
