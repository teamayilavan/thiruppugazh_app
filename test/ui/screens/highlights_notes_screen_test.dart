import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/practice_settings_provider.dart';
import 'package:thiruppugazh/ui/screens/highlights_notes_screen.dart';

/// Returns empty highlight/note lists without touching the database, so
/// the screen's layout can be checked on its own.
class _EmptySongRepository extends SongRepository {
  @override
  Future<List<Map<String, dynamic>>> getHighlightsWithSongs() async => [];

  @override
  Future<List<Map<String, dynamic>>> getNotesWithSongs() async => [];
}

Widget _wrapped() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SongRepository>(
        create: (_) => _EmptySongRepository(),
      ),
      ChangeNotifierProvider(create: (_) => PracticeSettingsProvider()),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HighlightsNotesScreen(),
    ),
  );
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Finder tabBarInAppBar() =>
      find.descendant(of: find.byType(AppBar), matching: find.byType(TabBar));

  testWidgets('practice layer off: the exact pre-Phase-2 layout -- no '
      'Arupadai Veedu entry, TabBar back in the AppBar (rule 7)', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.practiceEnabledPrefsKey: false,
    });
    await tester.pumpWidget(_wrapped());
    await tester.pumpAndSettle();

    expect(find.text(l10n.arupadaiVeedu), findsNothing);
    expect(find.text(l10n.arupadaiVeeduSubtitle), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(find.byType(TabBar), findsOneWidget);
    expect(tabBarInAppBar(), findsOneWidget);
    expect(find.text(l10n.highlights), findsOneWidget);
    expect(find.text(l10n.notes), findsOneWidget);
  });

  testWidgets('practice layer on: shows the Arupadai Veedu entry above the '
      'Highlights/Notes tabs', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.practiceEnabledPrefsKey: true,
    });
    await tester.pumpWidget(_wrapped());
    await tester.pumpAndSettle();

    expect(find.text(l10n.arupadaiVeedu), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(tabBarInAppBar(), findsNothing);
    expect(find.text(l10n.highlights), findsOneWidget);
    expect(find.text(l10n.notes), findsOneWidget);
  });

  testWidgets('turning the practice layer off in Settings removes the entry '
      'immediately, without a remount', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.practiceEnabledPrefsKey: true,
    });
    await tester.pumpWidget(_wrapped());
    await tester.pumpAndSettle();
    expect(find.text(l10n.arupadaiVeedu), findsOneWidget);

    final context = tester.element(find.byType(HighlightsNotesScreen));
    await Provider.of<PracticeSettingsProvider>(
      context,
      listen: false,
    ).setEnabled(false);
    await tester.pumpAndSettle();

    expect(find.text(l10n.arupadaiVeedu), findsNothing);
    expect(tabBarInAppBar(), findsOneWidget);
  });
}
