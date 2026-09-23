import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/providers/practice_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PracticeSettingsProvider', () {
    test('enabled defaults to false on a fresh profile', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);
      expect(provider.enabled, isFalse);
      expect(provider.onboardingComplete, isFalse);
      expect(provider.sankalpam, isNull);
    });

    test('setEnabled persists across reload', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setEnabled(true);
      expect(provider.enabled, isTrue);

      final reloaded = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);
      expect(reloaded.enabled, isTrue);
    });

    test('choosing justLooking forces enabled false', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setSankalpam(Sankalpam.justLooking);

      expect(provider.enabled, isFalse);
      expect(provider.onboardingComplete, isTrue);
      expect(provider.sankalpam, Sankalpam.justLooking);
    });

    test('choosing a non-justLooking sankalpam enables the layer', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setSankalpam(Sankalpam.dailyPractice);

      expect(provider.enabled, isTrue);
      expect(provider.sankalpam, Sankalpam.dailyPractice);
    });

    test('markFirstRunIfUnset stamps once and never overwrites', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      expect(provider.daysSinceFirstRun, 0);
      await provider.markFirstRunIfUnset();
      final prefs = await SharedPreferences.getInstance();
      final firstStamp = prefs.getString('practice_first_run_date');
      expect(firstStamp, isNotNull);

      await provider.markFirstRunIfUnset();
      expect(prefs.getString('practice_first_run_date'), firstStamp);
    });

    test(
      'an invalid stored sankalpam falls back to null, not a crash',
      () async {
        SharedPreferences.setMockInitialValues({
          'practice_sankalpam': 'not_a_real_value',
        });
        final provider = PracticeSettingsProvider();
        await Future.delayed(Duration.zero);
        expect(provider.sankalpam, isNull);
        expect(provider.onboardingComplete, isFalse);
      },
    );

    test(
      'notifyAsked and notifyOptedIn default to false, reminderTime to 07:00',
      () async {
        final provider = PracticeSettingsProvider();
        await Future.delayed(Duration.zero);
        expect(provider.notifyAsked, isFalse);
        expect(provider.notifyOptedIn, isFalse);
        expect(provider.reminderTime, const TimeOfDay(hour: 7, minute: 0));
      },
    );

    test(
      'setNotifyOptedIn(true) persists across reload -- the "Turn on" answer',
      () async {
        final provider = PracticeSettingsProvider();
        await Future.delayed(Duration.zero);

        await provider.setNotifyOptedIn(true);
        expect(provider.notifyOptedIn, isTrue);

        final reloaded = PracticeSettingsProvider();
        await Future.delayed(Duration.zero);
        expect(reloaded.notifyOptedIn, isTrue);
      },
    );

    test('notifyOptedIn stays false after "not now" even once notifyAsked is '
        'true -- being asked is not the same as opting in', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      // Mirrors main_wrapper.dart's flow for a "not now" answer: asked
      // is recorded, opted-in is explicitly recorded false.
      await provider.setNotifyAsked(true);
      await provider.setNotifyOptedIn(false);

      expect(provider.notifyAsked, isTrue);
      expect(provider.notifyOptedIn, isFalse);

      final reloaded = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);
      expect(reloaded.notifyAsked, isTrue);
      expect(reloaded.notifyOptedIn, isFalse);
    });

    test('setNotifyAsked persists across reload', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setNotifyAsked(true);
      expect(provider.notifyAsked, isTrue);

      final reloaded = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);
      expect(reloaded.notifyAsked, isTrue);
    });

    test('setReminderTime persists the chosen time across reload', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setReminderTime(const TimeOfDay(hour: 21, minute: 45));
      expect(provider.reminderTime, const TimeOfDay(hour: 21, minute: 45));

      final reloaded = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);
      expect(reloaded.reminderTime, const TimeOfDay(hour: 21, minute: 45));
    });

    test('setReminderTime handles midnight correctly', () async {
      final provider = PracticeSettingsProvider();
      await Future.delayed(Duration.zero);

      await provider.setReminderTime(const TimeOfDay(hour: 0, minute: 0));
      expect(provider.reminderTime, const TimeOfDay(hour: 0, minute: 0));
    });

    test(
      'an out-of-range stored reminder time falls back to the 07:00 default',
      () async {
        SharedPreferences.setMockInitialValues({
          'practice_reminder_time': 5000, // invalid: > 1439 minutes
        });
        final provider = PracticeSettingsProvider();
        await Future.delayed(Duration.zero);
        expect(provider.reminderTime, const TimeOfDay(hour: 7, minute: 0));
      },
    );
  });
}
