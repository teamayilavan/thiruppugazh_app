import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/song_sections.dart';

const _button = ValueKey('song_listen_button');

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onListen,
  String language = 'en',
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => LyricsFontSizeProvider(),
      child: MaterialApp(
        theme: lightTheme,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MayuragiriLyricsSection(
            lines: const ['விந்ததில் ஊறி', 'விண்டு விடாமல்'],
            tuneLength: 2,
            onListen: onListen,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final language in ['en', 'ta']) {
    testWidgets('Listen is a tall button across the page, $language', (
      tester,
    ) async {
      var opened = 0;
      await _pump(tester, onListen: () => opened++, language: language);
      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byKey(_button));
      expect(size.height, greaterThanOrEqualTo(56));
      expect(size.width, 320 - 32);
      await tester.tap(find.byKey(_button));
      expect(opened, 1);
    });
  }

  testWidgets('no Listen button when the song cannot be read', (tester) async {
    await _pump(tester);
    expect(find.byKey(_button), findsNothing);
  });
}
