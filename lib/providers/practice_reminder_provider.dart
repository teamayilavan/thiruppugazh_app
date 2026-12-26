import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_ta.dart';
import '../services/reminder_notification_service.dart';
import '../utils/app_logger.dart';
import '../utils/local_date.dart';
import 'learning_provider.dart';

/// The [PracticeReminderProvider], following the [LearningProvider] above it.
/// Not lazy: the reminders must be planned again each time the app opens, not
/// only when a page showing their switch is built.
ChangeNotifierProxyProvider<LearningProvider, PracticeReminderProvider>
practiceReminderProvider({ReminderNotificationService? notificationService}) =>
    ChangeNotifierProxyProvider(
      lazy: false,
      create: (_) =>
          PracticeReminderProvider(notificationService: notificationService),
      update: (_, learning, reminder) => reminder!..learning = learning,
    );

/// The opt-in practice reminder. It reminds only on days with practice
/// due, and never when no song is being learned. Notifications cannot check
/// anything when they fire, so a week of them is scheduled ahead, from the
/// first day something is due, and re-planned whenever the learning changes
/// or the app opens.
class PracticeReminderProvider with ChangeNotifier {
  PracticeReminderProvider({
    ReminderNotificationService? notificationService,
    DateTime Function()? clock,
  }) : _notifications = notificationService ?? ReminderNotificationService(),
       _clock = clock ?? DateTime.now {
    ready = _load();
  }

  /// 7 in the evening, after the day's work, until the devotee picks a time.
  static const int _defaultMinutes = 19 * 60;

  final ReminderNotificationService _notifications;
  final DateTime Function() _clock;

  late final Future<void> ready;

  bool _enabled = false; // never opt a devotee in silently
  int _minutes = _defaultMinutes;
  LearningProvider? _learning;

  /// What was last scheduled; 'off' when nothing is, null if that failed.
  String? _scheduled = 'off';
  Future<void> _syncing = Future.value();

  bool get enabled => _enabled;

  TimeOfDay get time => TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60);

  /// Completes when the latest re-planning has finished.
  Future<void> get synced => _syncing;

  /// The learning to follow. Set again whenever it changes; re-plans after
  /// the current frame, never during a build.
  set learning(LearningProvider value) {
    _learning = value;
    final previous = _syncing;
    _syncing = Future(() => previous).then((_) => _sync());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled =
        prefs.getBool(AppConstants.practiceReminderEnabledPrefsKey) ?? false;
    final saved = prefs.getInt(AppConstants.practiceReminderTimePrefsKey);
    if (saved != null && saved >= 0 && saved < 24 * 60) _minutes = saved;
    notifyListeners();
  }

  /// Asks for the notification permission and, if given, turns the
  /// reminder on. Returns false, leaving it off, if refused.
  Future<bool> enable() async {
    await ready;
    if (!await _notifications.requestPermission()) return false;
    _enabled = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.practiceReminderEnabledPrefsKey, true);
    notifyListeners();
    await _resync();
    return true;
  }

  Future<void> disable() async {
    await ready;
    _enabled = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.practiceReminderEnabledPrefsKey, false);
    notifyListeners();
    await _resync();
  }

  Future<void> setTime(TimeOfDay value) async {
    await ready;
    _minutes = value.hour * 60 + value.minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.practiceReminderTimePrefsKey, _minutes);
    notifyListeners();
    await _resync();
  }

  Future<void> _resync() {
    _syncing = _syncing.then((_) => _sync());
    return _syncing;
  }

  /// Schedules or cancels to match the learning now. Does nothing when the
  /// outcome is what was scheduled last.
  Future<void> _sync() async {
    try {
      await ready;
      final learning = _learning;
      final active =
          _enabled &&
          learning != null &&
          learning.isLoaded &&
          !learning.loadFailed &&
          learning.entries.any((e) => !e.learning.paused);
      bool hasPractice(DateTime at) => learning!.plan(at: at).cards.isNotEmpty;
      // Once something is due it stays due, so the first such day settles the
      // whole schedule.
      final want = active
          ? '$_minutes|${_firstPracticeDay(hasPractice)}|${dateKey(_clock())}'
          : 'off';
      if (want == _scheduled) return;
      // Unknown until it is done, so a failure is tried again next time.
      _scheduled = null;
      if (!active) {
        await _notifications.cancelPractice();
        _scheduled = want;
        return;
      }
      final l10n = await _localizations();
      final done = await _notifications.schedulePractice(
        time,
        hasPractice: hasPractice,
        title: l10n.reminderNotificationTitle,
        body: l10n.practiceReminderBody,
      );
      if (done) _scheduled = want;
    } catch (e, st) {
      AppLogger.error(
        'Planning the practice reminder failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  String? _firstPracticeDay(bool Function(DateTime) hasPractice) {
    final now = _clock();
    for (var i = 0; i < ReminderNotificationService.practiceHorizonDays; i++) {
      final at = DateTime(
        now.year,
        now.month,
        now.day + i,
        time.hour,
        time.minute,
      );
      if (at.isAfter(now) && hasPractice(at)) return dateKey(at);
    }
    return null;
  }

  /// The notification's text in the app's language, read without a
  /// [BuildContext], as the daily reminder does.
  Future<AppLocalizations> _localizations() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.languagePrefsKey) == 'en'
        ? AppLocalizationsEn()
        : AppLocalizationsTa();
  }
}
