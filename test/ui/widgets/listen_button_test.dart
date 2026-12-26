import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/repositories/song_repository.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/keep_screen_on_provider.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/reading_state_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/song_detail_screen.dart';
import 'package:thiruppugazh/ui/widgets/raised_tile.dart';

import '../../support/fake_learning_store.dart';
import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';

const _button = ValueKey('song_listen_button');

Future<void> _pump(
  WidgetTester tester, {
  List<String> split = const ['விந்ததில் ஊறி', 'விண்டு விடாமல்'],
  String language = 'en',
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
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
        theme: lightTheme,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SongDetailScreen(song: learningSong(split: split)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  for (final language in ['en', 'ta']) {
    testWidgets('Listen floats, raised, from the top of the song, $language', (
      tester,
    ) async {
      await _pump(tester, language: language);
      expect(tester.takeException(), isNull);
      expect(find.byKey(_button).hitTestable(), findsOneWidget);
      expect(tester.widget<RaisedAction>(find.byKey(_button)).raised, isTrue);
      expect(
        tester.getSize(find.byKey(_button)).height,
        greaterThanOrEqualTo(48),
      );
    });
  }

  testWidgets('scrolled to the end, Listen covers none of the buttons', (
    tester,
  ) async {
    await _pump(tester);
    final scroll = find.byType(CustomScrollView);
    for (var i = 0; i < 12; i++) {
      await tester.drag(scroll, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 100));
    }
    final last = find.descendant(of: scroll, matching: find.byType(RaisedTile));
    expect(
      tester.getRect(last.last).bottom,
      lessThanOrEqualTo(tester.getRect(find.byKey(_button)).top),
    );
  });

  testWidgets('no Listen without word-separated lyrics', (tester) async {
    await _pump(tester, split: const []);
    expect(find.byKey(_button), findsNothing);
  });

  testWidgets('no Listen off Android', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await _pump(tester);
    expect(find.byKey(_button), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
