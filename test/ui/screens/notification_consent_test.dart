import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/language_provider.dart';
import 'package:thiruppugazh/providers/lyrics_language_provider.dart';
import 'package:thiruppugazh/providers/practice_settings_provider.dart';
import 'package:thiruppugazh/providers/theme_provider.dart';
import 'package:thiruppugazh/services/notification_service.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/settings_screen.dart';

/// Records what would have been scheduled/cancelled instead of touching
/// the `flutter_local_notifications` platform channel -- the only way to
/// observe consent handling in a test, since actual OS scheduling isn't
/// meaningfully testable without a real platform (see
/// `test/services/notification_service_test.dart`).
class _SpyNotificationService implements NotificationService {
  final List<TimeOfDay> scheduled = [];
  int cancelAllCalls = 0;
  int permissionRequests = 0;

  @override
  Future<void> scheduleDaily(TimeOfDay time) async => scheduled.add(time);

  @override
  Future<void> cancelAll() async => cancelAllCalls++;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<bool> notificationsEnabled() async => true;
}

Widget _settings(_SpyNotificationService spy) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => LyricsLanguageProvider()),
      ChangeNotifierProvider(create: (_) => PracticeSettingsProvider()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(notificationService: spy),
    ),
  );
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  /// Opens the Settings reminder-time picker and confirms it (the picker
  /// returns its initial time on OK), then lets the async save settle.
  Future<void> pickReminderTime(WidgetTester tester) async {
    await tester.tap(find.text(l10n.reminderTimeLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  group('Settings reminder-time picker (C1)', () {
    testWidgets('never schedules for a devotee who has not been asked yet, '
        'but still saves the chosen time', (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.practiceEnabledPrefsKey: true,
        AppConstants.practiceReminderTimePrefsKey: 6 * 60 + 30,
      });
      final spy = _SpyNotificationService();
      await tester.pumpWidget(_settings(spy));
      await tester.pumpAndSettle();

      await pickReminderTime(tester);

      expect(
        spy.scheduled,
        isEmpty,
        reason: 'no consent was ever given -- nothing may be scheduled',
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt(AppConstants.practiceReminderTimePrefsKey),
        6 * 60 + 30,
        reason: 'the preferred time is still persisted for a later opt-in',
      );
    });

    testWidgets('never schedules for a devotee who answered "Not now"', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.practiceEnabledPrefsKey: true,
        AppConstants.practiceNotifyAskedPrefsKey: true,
        AppConstants.practiceNotifyOptedInPrefsKey: false,
      });
      final spy = _SpyNotificationService();
      await tester.pumpWidget(_settings(spy));
      await tester.pumpAndSettle();

      await pickReminderTime(tester);

      expect(spy.scheduled, isEmpty);
    });

    testWidgets('reschedules at the picked time for a devotee who opted in', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.practiceEnabledPrefsKey: true,
        AppConstants.practiceNotifyAskedPrefsKey: true,
        AppConstants.practiceNotifyOptedInPrefsKey: true,
        AppConstants.practiceReminderTimePrefsKey: 5 * 60 + 15,
      });
      final spy = _SpyNotificationService();
      await tester.pumpWidget(_settings(spy));
      await tester.pumpAndSettle();

      await pickReminderTime(tester);

      expect(spy.scheduled, [const TimeOfDay(hour: 5, minute: 15)]);
    });
  });

  group('day-3 sheet answer (C1)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        AppConstants.practiceEnabledPrefsKey: true,
      });
    });

    Future<PracticeSettingsProvider> loadedSettings() async {
      final settings = PracticeSettingsProvider();
      // Let the constructor's async prefs load land before writing.
      await Future<void>.delayed(Duration.zero);
      return settings;
    }

    test('"Not now" cancels anything already scheduled and schedules '
        'nothing', () async {
      final settings = await loadedSettings();
      final spy = _SpyNotificationService();

      await applyNotificationIntroAnswer(
        wantsNotifications: false,
        settings: settings,
        service: spy,
      );

      expect(spy.cancelAllCalls, 1);
      expect(spy.scheduled, isEmpty);
      expect(spy.permissionRequests, 0);
      expect(settings.notifyAsked, isTrue);
      expect(settings.notifyOptedIn, isFalse);
    });

    test('"Turn on" requests permission and schedules', () async {
      final settings = await loadedSettings();
      final spy = _SpyNotificationService();

      await applyNotificationIntroAnswer(
        wantsNotifications: true,
        settings: settings,
        service: spy,
      );

      expect(spy.permissionRequests, 1);
      expect(spy.scheduled, [settings.reminderTime]);
      expect(settings.notifyAsked, isTrue);
      expect(settings.notifyOptedIn, isTrue);
    });
  });
}
