import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/services/screen_awake_service.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/listen_screen.dart';

import '../../support/fake_speech_engine.dart';

final _song = Song.fromMap({
  'id': 100,
  'title': 'விந்ததில் ஊறி',
  'kaumaram_id': '100',
  'tune_list': '["தந்தன", "தந்தன"]',
  'mayuragiri_lyrics_separated':
      '["விந்ததில் ஊறி", "வெந்தது கோடி – இனிமேலோ", "விண்டு விடாமல்"]',
  'english_title': 'vindhadhil URi',
  'english_lyrics_list':
      '["vindhadhil URi", "vendhadhu kOdi ...... inimElO", "viNdu vidAmal"]',
});

final _tamilOnly = Song.fromMap({
  'id': 1,
  'title': 'விந்ததில் ஊறி',
  'kaumaram_id': '1',
  'mayuragiri_lyrics_separated': '["விந்ததில் ஊறி"]',
});

void main() {
  late FakeSpeechEngine engine;

  Future<void> open(
    WidgetTester tester,
    String language,
    ThemeData theme, {
    LyricsLanguage lyrics = LyricsLanguage.tamil,
    Song? song,
  }) async {
    SharedPreferences.setMockInitialValues({});
    engine = FakeSpeechEngine();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LyricsFontSizeProvider()),
          ChangeNotifierProvider(
            create: (_) => LyricsLanguageProvider()..setLyricsLanguage(lyrics),
          ),
        ],
        child: MaterialApp(
          theme: theme,
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListenScreen(song: song ?? _song, engine: engine),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('tapping a line reads it; Pause stops; leaving frees the voice', (
    tester,
  ) async {
    await open(tester, 'en', lightTheme);
    await tester.tap(find.text('வெந்தது கோடி – இனிமேலோ', findRichText: true));
    await tester.pump();
    expect(engine.played.single, startsWith('வெந்தது கோடி'));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.byTooltip('Play'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    expect(engine.released, isTrue);
  });

  testWidgets('a voice that cannot start says so', (tester) async {
    await open(tester, 'en', lightTheme);
    engine.fail = true;
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('The voice could not start. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('shows English letters when the lyrics are in English', (
    tester,
  ) async {
    await open(tester, 'en', lightTheme, lyrics: LyricsLanguage.english);
    expect(find.text('vindhadhil URi'), findsWidgets);
    expect(find.textContaining('ஊறி', findRichText: true), findsNothing);
    await tester.tap(
      find.text('vendhadhu kOdi ...... inimElO', findRichText: true),
    );
    await tester.pump();
    expect(engine.played.length, 1);
  });

  testWidgets('says so when a song has no English letters', (tester) async {
    await open(
      tester,
      'en',
      lightTheme,
      lyrics: LyricsLanguage.english,
      song: _tamilOnly,
    );
    expect(find.text('விந்ததில் ஊறி', findRichText: true), findsWidgets);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ListenScreen)),
    )!;
    expect(find.textContaining(l10n.englishLyricsUnavailable), findsOneWidget);
  });

  testWidgets('fits a narrow phone in Tamil, dark', (tester) async {
    await open(tester, 'ta', darkTheme);
    expect(tester.takeException(), isNull);
    expect(find.text('ஆண் குரல்'), findsOneWidget);
  });

  testWidgets('the screen is kept on only while reading', (tester) async {
    ScreenAwakeService.resetForTesting();
    ScreenAwakeService.sender = (_) async {};
    addTearDown(ScreenAwakeService.resetForTesting);
    await open(tester, 'en', lightTheme);
    expect(ScreenAwakeService.holders, 0);

    final line = find.text('விண்டு விடாமல்', findRichText: true);
    await tester.tap(line);
    await tester.pump();
    expect(ScreenAwakeService.holders, 1);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(ScreenAwakeService.holders, 0);

    // Leaving in the middle of a line lets go too.
    await tester.tap(line);
    await tester.pump();
    expect(ScreenAwakeService.holders, 1);
    await tester.pumpWidget(const SizedBox());
    expect(ScreenAwakeService.holders, 0);
  });
}
