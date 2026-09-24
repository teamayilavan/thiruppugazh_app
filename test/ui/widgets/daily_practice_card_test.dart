import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/services/festival_service.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/daily_practice_card.dart';

/// [DailyPracticeCardBody] is rendered directly here (rather than through
/// [DailyPracticeCard]) with an injected [hymn]/[festival], so these tests
/// don't need the real on-device database that [DailyPracticeCard]'s async
/// hymn load depends on -- see the class doc on [DailyPracticeCardBody]
/// for why it's factored out (same reasoning as `ArupadaiPanelGrid` in
/// `arupadai_screen_test.dart`).
Song _song() {
  return Song(
    id: 1,
    kaumaramId: '1',
    title: 'திருப்புகழ் தலைப்பு',
    place: 'திருத்தணி',
    tune: '',
    lyrics: '',
    lyricsList: const [],
    tuneList: const [],
    words: const [],
    meanings: const [],
    pathavurai: '',
    patham: const [],
  );
}

Widget _wrapped({required Festival? festival, bool todayComplete = false}) {
  return ChangeNotifierProvider<LyricsLanguageProvider>(
    create: (_) => LyricsLanguageProvider(),
    child: MaterialApp(
      theme: lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DailyPracticeCardBody(
          hymn: _song(),
          festival: festival,
          todayComplete: todayComplete,
        ),
      ),
    ),
  );
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('shows no festival line on an ordinary day (festival: null)', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(festival: null));
    await tester.pumpAndSettle();

    expect(find.text(l10n.todaysHymn), findsOneWidget);
    expect(find.text(l10n.festivalSkandaSashti), findsNothing);
    expect(find.text(l10n.festivalThaiPoosam), findsNothing);
    expect(find.text(l10n.festivalVaikasiVisakam), findsNothing);
    expect(find.text(l10n.festivalKarthigaiDeepam), findsNothing);
    expect(find.text(l10n.festivalKarthigaiNakshatram), findsNothing);
    expect(find.text(l10n.festivalTuesday), findsNothing);
  });

  testWidgets('shows the Skanda Sashti line on a Skanda Sashti day', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(festival: Festival.skandaSashti));
    await tester.pumpAndSettle();

    expect(find.text(l10n.festivalSkandaSashti), findsOneWidget);
  });

  testWidgets('shows the Karthigai Deepam line, not the generic label', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(festival: Festival.karthigaiDeepam));
    await tester.pumpAndSettle();

    expect(find.text(l10n.festivalKarthigaiDeepam), findsOneWidget);
    expect(find.text(l10n.festivalKarthigaiNakshatram), findsNothing);
  });

  testWidgets('shows the generic Karthigai nakshatram line on a plain '
      'monthly occurrence', (tester) async {
    await tester.pumpWidget(_wrapped(festival: Festival.karthigaiNakshatram));
    await tester.pumpAndSettle();

    expect(find.text(l10n.festivalKarthigaiNakshatram), findsOneWidget);
    expect(find.text(l10n.festivalKarthigaiDeepam), findsNothing);
  });

  testWidgets('shows the Tuesday line on a plain Tuesday', (tester) async {
    await tester.pumpWidget(_wrapped(festival: Festival.tuesday));
    await tester.pumpAndSettle();

    expect(find.text(l10n.festivalTuesday), findsOneWidget);
  });

  testWidgets('still shows the hymn title and place regardless of festival', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(festival: Festival.thaiPoosam));
    await tester.pumpAndSettle();

    expect(find.text('திருப்புகழ் தலைப்பு'), findsOneWidget);
    expect(find.text('திருத்தணி'), findsOneWidget);
  });

  testWidgets('shows the completed-today check icon when todayComplete', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(festival: null, todayComplete: true));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });
}
