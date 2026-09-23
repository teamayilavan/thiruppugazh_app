import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// The devotee's stated intent, chosen once during onboarding (T1.9).
/// `justLooking` is the one choice that turns the whole practice layer off.
enum Sankalpam { dailyPractice, meanings, temples, justLooking }

/// Master switch and onboarding state for the optional daily-practice layer.
/// Every practice feature (T1.4 onward) must check [enabled] and render
/// nothing when it is false — this provider is the single source of truth
/// for that opt-out (standing rule 7).
class PracticeSettingsProvider with ChangeNotifier {
  // 07:00 -- a plain, unremarkable default reminder time until the devotee
  // picks their own in Settings.
  static const int _defaultReminderMinutes = 7 * 60;

  bool _enabled = false; // default OFF — never opt a user in silently
  Sankalpam? _sankalpam; // null = onboarding not completed
  DateTime? _firstRun;
  bool _notifyAsked = false; // T2.2's day-3 ask -- set once, never re-asked
  // The devotee's actual *answer* to the day-3 sheet -- distinct from
  // [_notifyAsked] (which only records that the sheet was shown). This is
  // the real opt-in flag: true only after "Turn on"; false after "not now",
  // a dismiss, or before the sheet has ever been shown. Scheduling must
  // never rely on ambient OS permission state as a stand-in for this --
  // pre-Android-13 devices report notifications as OS-enabled by default
  // even when this app never asked and the devotee said no.
  bool _notifyOptedIn = false;
  // Reminder time, stored as minutes since midnight (0-1439) rather than a
  // `TimeOfDay` -- `TimeOfDay` has no built-in prefs codec, and a plain int
  // is the simplest stable encoding. See [reminderTime] / [setReminderTime].
  int _reminderMinutesSinceMidnight = _defaultReminderMinutes;

  bool get enabled => _enabled;

  bool get onboardingComplete => _sankalpam != null;

  Sankalpam? get sankalpam => _sankalpam;

  /// Whether the day-3 notification sheet (T2.2) has already been shown.
  /// Set true regardless of the devotee's answer -- never asked twice.
  bool get notifyAsked => _notifyAsked;

  /// The devotee's actual opt-in answer -- true only after tapping "Turn
  /// on" in the day-3 sheet. This, not OS permission state, is the source
  /// of truth for whether the daily verse notification should be
  /// (re)scheduled on later app opens.
  bool get notifyOptedIn => _notifyOptedIn;

  /// The devotee's chosen time for the daily verse notification.
  /// Defaults to 07:00 until explicitly changed in Settings.
  TimeOfDay get reminderTime => TimeOfDay(
    hour: _reminderMinutesSinceMidnight ~/ 60,
    minute: _reminderMinutesSinceMidnight % 60,
  );

  /// Whole days since first run, gating the notification ask (T2.2).
  /// 0 when first run hasn't been recorded yet.
  int get daysSinceFirstRun {
    final firstRun = _firstRun;
    if (firstRun == null) return 0;
    final start = DateTime(firstRun.year, firstRun.month, firstRun.day);
    final today = DateTime.now();
    final now = DateTime(today.year, today.month, today.day);
    return now.difference(start).inDays;
  }

  PracticeSettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(AppConstants.practiceEnabledPrefsKey) ?? false;

    final savedSankalpam = prefs.getString(
      AppConstants.practiceSankalpamPrefsKey,
    );
    if (savedSankalpam != null) {
      try {
        _sankalpam = Sankalpam.values.byName(savedSankalpam);
      } catch (_) {
        _sankalpam = null;
      }
    }

    final savedFirstRun = prefs.getString(
      AppConstants.practiceFirstRunPrefsKey,
    );
    if (savedFirstRun != null) {
      _firstRun = DateTime.tryParse(savedFirstRun);
    }

    _notifyAsked =
        prefs.getBool(AppConstants.practiceNotifyAskedPrefsKey) ?? false;
    _notifyOptedIn =
        prefs.getBool(AppConstants.practiceNotifyOptedInPrefsKey) ?? false;

    final savedReminderMinutes = prefs.getInt(
      AppConstants.practiceReminderTimePrefsKey,
    );
    if (savedReminderMinutes != null &&
        savedReminderMinutes >= 0 &&
        savedReminderMinutes < 24 * 60) {
      _reminderMinutesSinceMidnight = savedReminderMinutes;
    }

    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.practiceEnabledPrefsKey, value);
    notifyListeners();
  }

  /// Records the devotee's onboarding choice. `justLooking` forces
  /// [enabled] to false; every other choice is itself an opt-in, so it
  /// turns the layer on.
  Future<void> setSankalpam(Sankalpam value) async {
    _sankalpam = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.practiceSankalpamPrefsKey, value.name);
    notifyListeners();

    await setEnabled(value != Sankalpam.justLooking);
  }

  /// Stamps first run exactly once. Later calls are no-ops so the
  /// day-3 notification gate (T2.2) has a stable anchor date.
  Future<void> markFirstRunIfUnset() async {
    if (_firstRun != null) return;
    _firstRun = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.practiceFirstRunPrefsKey,
      _firstRun!.toIso8601String(),
    );
    notifyListeners();
  }

  /// Records the devotee's answer to the day-3 notification sheet (T2.2).
  /// Called with `true` whatever the answer -- grant or deny -- so the
  /// sheet is never shown a second time.
  Future<void> setNotifyAsked(bool value) async {
    _notifyAsked = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.practiceNotifyAskedPrefsKey, value);
    notifyListeners();
  }

  /// Records the devotee's actual answer to the day-3 sheet: `true` only
  /// for "Turn on", `false` for "not now" or a dismiss. Callers must gate
  /// notification scheduling on this -- never on OS permission state alone
  /// (see [notifyOptedIn]'s doc comment for why).
  Future<void> setNotifyOptedIn(bool value) async {
    _notifyOptedIn = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.practiceNotifyOptedInPrefsKey, value);
    notifyListeners();
  }

  /// Persists the devotee's chosen daily-notification time.
  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderMinutesSinceMidnight = time.hour * 60 + time.minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      AppConstants.practiceReminderTimePrefsKey,
      _reminderMinutesSinceMidnight,
    );
    notifyListeners();
  }
}
