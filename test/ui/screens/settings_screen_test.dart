import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/auto_backup_status_provider.dart';
import 'package:thiruppugazh/providers/keep_screen_on_provider.dart';
import 'package:thiruppugazh/providers/language_provider.dart';
import 'package:thiruppugazh/providers/lyrics_font_size_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/providers/practice_reminder_provider.dart';
import 'package:thiruppugazh/providers/reminder_settings_provider.dart';
import 'package:thiruppugazh/providers/theme_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/contact_screen.dart';
import 'package:thiruppugazh/ui/screens/credits_screen.dart';
import 'package:thiruppugazh/ui/screens/discover_screen.dart';
import 'package:thiruppugazh/ui/screens/settings_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';

Widget _wrapped() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
      ChangeNotifierProvider(create: (_) => LyricsFontSizeProvider()),
      ChangeNotifierProvider(create: (_) => ReminderSettingsProvider()),
      ChangeNotifierProvider(create: (_) => PracticeReminderProvider()),
      ChangeNotifierProvider(create: (_) => AutoBackupStatusProvider()),
      ChangeNotifierProvider(create: (_) => KeepScreenOnProvider()),
      ChangeNotifierProvider(create: (_) => MascotProvider()),
    ],
    child: MaterialApp(
      theme: lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SettingsScreen(),
    ),
  );
}

/// A tall phone, so the whole page is built and on screen at once.
Future<void> _pumpTall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_wrapped());
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final row = find.byKey(const ValueKey('stickers_tile'));

  testWidgets('a Stickers row on Android, while the peacock is shown', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('no Stickers row with the peacock hidden', (tester) async {
    SharedPreferences.setMockInitialValues({'show_mascot': false});
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    expect(row, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('no Stickers row on iOS', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    expect(row, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the practice reminder sits under the daily one', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.practiceReminderEnabledPrefsKey: true,
      AppConstants.practiceReminderTimePrefsKey: 6 * 60 + 30,
    });
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    )!;
    final daily = find.text(l10n.dailyReminder);
    final practice = find.text(l10n.practiceReminder);
    expect(practice, findsOneWidget);
    expect(
      tester.getTopLeft(practice).dy,
      greaterThan(tester.getTopLeft(daily).dy),
    );
    final toggle = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('practice_reminder_switch')),
    );
    expect(toggle.value, isTrue);
    expect(
      find.byKey(const ValueKey('practice_reminder_time')),
      findsOneWidget,
    );
  });

  testWidgets('the peacock switch is on by default and can be turned off', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final finder = find.byKey(const ValueKey('show_mascot_switch'));
    expect(find.text('Show the peacock'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(finder).value, isTrue);

    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(finder).value, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AppConstants.showMascotPrefsKey), isFalse);
  });

  testWidgets('the open fan sits between the About links and the privacy line', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    )!;
    final fan = find.byType(MascotFace);
    final lastLink = find.text(l10n.viewSourceCode);
    final lock = find.text(l10n.dataStaysOnPhone);
    expect(fan, findsOneWidget);
    expect(
      tester.getTopLeft(fan).dy,
      greaterThan(tester.getBottomLeft(lastLink).dy),
    );
    expect(tester.getBottomLeft(fan).dy, lessThan(tester.getTopLeft(lock).dy));

    await tester.tap(find.byKey(const ValueKey('show_mascot_switch')));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('the lock icon is centred above the privacy line', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    )!;
    final lock = find.byIcon(Icons.lock_outline);
    final text = find.text(l10n.dataStaysOnPhone);
    expect(lock, findsOneWidget);
    expect(
      tester.getBottomLeft(lock).dy,
      lessThanOrEqualTo(tester.getTopLeft(text).dy),
    );
    expect(tester.getCenter(lock).dx, closeTo(200, 1));
  });

  testWidgets('Credits opens its own page with the Mayuragiri credit', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    // The credits now live on their own page, not inline.
    expect(find.text('Mayuragiri.com Team'), findsNothing);
    final row = find.widgetWithText(ListTile, 'Credits');
    await tester.scrollUntilVisible(row, 300);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(CreditsScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mayuragiri.com Team'), 300);

    expect(find.text('Mayuragiri.com Team'), findsOneWidget);
    expect(find.text('Thiru. Subramaniyan, Devakottai'), findsOneWidget);

    // The outbound link button was intentionally removed -- the credit
    // text is enough, no button to visit mayuragiri.com.
    expect(find.byIcon(Icons.language), findsNothing);
    expect(
      find.widgetWithText(OutlinedButton, 'Visit Mayuragiri.com'),
      findsNothing,
    );
  });

  testWidgets(
    'About lists Discover, Credits, Contact, Privacy, updates, code',
    (tester) async {
      await _pumpTall(tester);
      await tester.pumpAndSettle();
      final titles = [
        'Discover features',
        'Credits',
        'Contact',
        'Privacy Policy',
        'Check for updates',
        'View Source Code on GitHub',
      ];
      final tops = [
        for (final t in titles)
          tester.getTopLeft(find.widgetWithText(ListTile, t)).dy,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]), reason: titles[i]);
      }
      expect(find.text('Your data stays on your device.'), findsOneWidget);
      expect(find.textContaining('No ads'), findsNothing);
    },
  );

  testWidgets('Contact opens its page; Credits no longer holds the email', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Credits'));
    await tester.pumpAndSettle();
    expect(find.text('teamayilavan@gmail.com'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Contact'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactScreen), findsOneWidget);
    expect(find.text('teamayilavan@gmail.com'), findsOneWidget);
  });

  testWidgets('Keep screen on: switch level with its title, hint below', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final title = find.text('Keep the screen on while reading');
    final hint = find.textContaining('Stops the screen from dimming');
    final toggle = find.descendant(
      of: find.byKey(const ValueKey('keep_screen_on_switch')),
      matching: find.byType(Switch),
    );
    expect(
      (tester.getCenter(toggle).dy - tester.getCenter(title).dy).abs(),
      lessThan(4),
    );
    expect(
      tester.getTopLeft(hint).dy,
      greaterThan(tester.getBottomLeft(title).dy),
    );
    expect(tester.getTopLeft(hint).dx, tester.getTopLeft(title).dx);

    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isTrue);
  });

  testWidgets('shows the installed version at the bottom', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Thiruppugazh',
      packageName: 'org.ayilavan.thiruppugazh',
      version: '1.7.0',
      buildNumber: '9',
      buildSignature: '',
    );
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Version 1.7.0 (9)'), 300);

    expect(find.text('Version 1.7.0 (9)'), findsOneWidget);
  });

  testWidgets('Check for updates asks first, naming Google Play', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    final button = find.widgetWithText(ListTile, 'Check for updates');
    await tester.scrollUntilVisible(button, 300);
    await tester.tap(button);
    await tester.pumpAndSettle();

    // Nothing opens without the confirmation, which names the site.
    expect(find.text('Open External Link'), findsOneWidget);
    expect(find.textContaining('play.google.com'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Open External Link'), findsNothing);
  });

  testWidgets('the store address is an https Google Play page', (tester) async {
    final uri = Uri.parse(AppConstants.playStoreUrl);
    expect(uri.scheme, 'https');
    expect(uri.host, 'play.google.com');
    expect(uri.queryParameters['id'], 'org.ayilavan.thiruppugazh');
  });

  testWidgets('keeping the screen on while reading is an opt-in switch', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    final tile = find.widgetWithText(
      SwitchListTile,
      'Keep the screen on while reading',
    );
    expect(tile, findsOneWidget);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);

    final provider = Provider.of<KeepScreenOnProvider>(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );
    expect(provider.enabled, isTrue);
  });

  testWidgets('the Discover features row opens the Discover page', (
    tester,
  ) async {
    // This test has no DiscoverProvider: the row must not depend on one.
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover features'));
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverScreen), findsOneWidget);
  });

  testWidgets('the page is called More', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'More'), findsOneWidget);
  });

  testWidgets('languages are chosen on the page, without a dialog', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final element = tester.element(find.byType(SettingsScreen));
    final language = Provider.of<LanguageProvider>(element, listen: false);
    final lyrics = Provider.of<LyricsLanguageProvider>(element, listen: false);
    expect(language.currentLanguage, AppLanguage.tamil);
    expect(lyrics.lyricsLanguage, LyricsLanguage.tamil);

    // The first "English" is App language, the second Lyrics language.
    await tester.tap(find.text('English').first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(language.currentLanguage, AppLanguage.english);
    expect(lyrics.lyricsLanguage, LyricsLanguage.tamil);

    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(lyrics.lyricsLanguage, LyricsLanguage.english);
  });

  testWidgets('theme cards set the theme', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final theme = Provider.of<ThemeProvider>(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );
    expect(theme.themeMode, ThemeMode.system);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(theme.themeMode, ThemeMode.dark);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(theme.themeMode, ThemeMode.system);
  });

  testWidgets('the size slider changes the lyric size and its preview', (
    tester,
  ) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();
    final size = Provider.of<LyricsFontSizeProvider>(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );
    expect(size.fontSize, 17.0);

    final slider = find.byType(Slider);
    await tester.scrollUntilVisible(slider, 200);
    // Drag to the far right: the largest step.
    await tester.drag(slider, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(size.fontSize, 26.0);

    final preview = tester.widget<Text>(
      find.text('அருக்கு மங்கையர் மலரடி வருடியெ'),
    );
    expect(preview.style?.fontSize, 26.0);

    // The value is saved under the existing key.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(AppConstants.lyricsFontSizePrefsKey), 26.0);
  });

  testWidgets('Tamil on a 360 dp phone lays out without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
          ChangeNotifierProvider(create: (_) => LyricsFontSizeProvider()),
          ChangeNotifierProvider(create: (_) => ReminderSettingsProvider()),
          ChangeNotifierProvider(create: (_) => PracticeReminderProvider()),
          ChangeNotifierProvider(create: (_) => AutoBackupStatusProvider()),
          ChangeNotifierProvider(create: (_) => KeepScreenOnProvider()),
          ChangeNotifierProvider(create: (_) => MascotProvider()),
        ],
        child: MaterialApp(
          theme: lightTheme,
          locale: const Locale('ta'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('தோற்றம்'), findsWidgets); // section heading and theme row
  });
}
