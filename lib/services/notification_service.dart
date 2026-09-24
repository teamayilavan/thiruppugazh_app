import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';
import '../data/database/database_helper.dart';
import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_ta.dart';
import '../utils/app_logger.dart';
import 'daily_selection_service.dart';

/// Pure gating check for T2.2's day-3 notification ask: the explanatory
/// sheet is offered once the devotee has been around for at least 3 days,
/// only while the practice layer is on (there's nothing to remind about
/// otherwise), and only if it hasn't been asked yet. No I/O, no clock
/// reads of its own -- every input is caller-supplied, so this is fully
/// unit-testable without a widget tree or SharedPreferences.
bool shouldOfferNotificationIntro({
  required bool practiceEnabled,
  required bool notifyAsked,
  required int daysSinceFirstRun,
}) {
  if (!practiceEnabled) return false;
  if (notifyAsked) return false;
  return daysSinceFirstRun >= 3;
}

/// Pure decision for whether an app-open should top up the rolling
/// notification schedule. All three conditions are required -- in
/// particular, [osAllowsNotifications] is never sufficient on its own:
/// pre-Android-13 devices report notifications as OS-enabled by default
/// even when this app never asked and the devotee explicitly said no in
/// the day-3 sheet. [notifyOptedIn] (the devotee's persisted "Turn on"
/// answer, distinct from merely having been asked) is the actual source
/// of truth for consent; the OS check exists only to avoid scheduling
/// into the void after the devotee later revokes permission from system
/// Settings.
bool shouldTopUpNotificationSchedule({
  required bool practiceEnabled,
  required bool notifyOptedIn,
  required bool osAllowsNotifications,
}) {
  return practiceEnabled && notifyOptedIn && osAllowsNotifications;
}

/// Schedules the single opt-in daily verse notification (T2.2).
///
/// There is exactly one notification *per day*, always the verse itself --
/// never a "come back" nudge. Since a local notification's content is
/// fixed at schedule time (there is no server, and this app does no
/// background fetch), a rolling window of [_windowDays] individual,
/// date-specific notifications is scheduled ahead of time, one per
/// calendar day, each carrying that day's deterministic verse (the same
/// [verseSongIdForDate] pick used for the onboarding preview and the home
/// screen's fallback selection -- identical across devices for the same
/// date, no RNG, no network). [scheduleDaily] is cheap to call repeatedly
/// -- it always cancels this feature's own notifications first -- so
/// callers simply call it again whenever the window should be topped up
/// (after the devotee opts in, after changing the reminder time, or on
/// app open) rather than tracking staleness themselves.
///
/// Works identically whether the OS notification permission is granted or
/// denied: scheduling always succeeds; the OS just won't surface anything
/// while permission is denied. No app feature reads or branches on that
/// permission state.
class NotificationService {
  NotificationService({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper();

  final DatabaseHelper _db;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'daily_verse';
  static const String _channelName = 'Daily verse';
  static const String _channelDescription =
      'One quiet notification a day with a verse from Thiruppugazh, '
      'generated entirely on this device.';

  // How far ahead notifications are pre-scheduled. Local scheduling has no
  // way to compute "today's" content on the day itself without the app
  // running, so this window is refreshed opportunistically (see class
  // doc) rather than scheduled once and forgotten.
  static const int _windowDays = 14;
  static const int _baseNotificationId = 7000;

  bool _pluginInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_pluginInitialized) return;
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: initSettings);
    _pluginInitialized = true;
  }

  /// Requests the OS notification permission. Must only be called right
  /// after the devotee taps "Turn on" in the explanatory sheet -- never
  /// cold, and the day-3 gate already guarantees this is reached at most
  /// once per install.
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidImpl != null) {
        return await androidImpl.requestNotificationsPermission() ?? false;
      }
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (iosImpl != null) {
        return await iosImpl.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return true; // desktop/other platforms: nothing to request
    } catch (e, st) {
      AppLogger.error(
        'Failed to request notification permission',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  /// Whether the OS currently allows this app to show notifications.
  /// Used to decide whether it's worth topping up the schedule on app
  /// open -- never to gate any other app feature.
  Future<bool> notificationsEnabled() async {
    await _ensureInitialized();
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidImpl != null) {
        return await androidImpl.areNotificationsEnabled() ?? false;
      }
      return true; // iOS/desktop: scheduling is harmless either way
    } catch (e, st) {
      AppLogger.error(
        'Failed to read notification permission state',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  /// Cancels this feature's own scheduled notifications and schedules a
  /// fresh [_windowDays]-day window at [time], one per calendar day, each
  /// carrying that day's deterministic verse. Silently does nothing if the
  /// corpus is empty (fresh-install edge case) -- never throws into the
  /// caller.
  Future<void> scheduleDaily(TimeOfDay time) async {
    await _ensureInitialized();
    await cancelAll();

    try {
      final allIds = await _db.getAllSongIds();
      if (allIds.isEmpty) return;
      final sortedIds = [...allIds]..sort();

      final now = DateTime.now();
      final title = await _resolveNotificationTitle();

      for (var offset = 0; offset < _windowDays; offset++) {
        final day = DateTime(
          now.year,
          now.month,
          now.day,
        ).add(Duration(days: offset));
        final fireAt = DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        );
        if (!fireAt.isAfter(now)) continue; // today's slot already passed

        final body = await _verseBodyForDate(day, sortedIds);
        if (body == null) continue;

        await _plugin.zonedSchedule(
          id: _baseNotificationId + offset,
          title: title,
          body: body,
          // TZDateTime.from() converts using fireAt.toUtc() -- Dart's own,
          // always-correct local-to-UTC conversion -- so the *instant* is
          // right no matter which Location is attached; the Location only
          // controls what zone name gets sent to the native side. tz.UTC
          // ('Etc/UTC') is used deliberately: it is the one zone name
          // guaranteed to resolve on both Android (`ZoneId.of`) and iOS
          // (`NSTimeZone timeZoneWithName:`) without needing a device
          // timezone-name lookup package, which isn't in this app's
          // dependency set.
          scheduledDate: tz.TZDateTime.from(fireAt, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          // Exact alarms need a separate, sensitive Android permission
          // this app doesn't request; a few minutes' slack for a daily
          // verse is not worth asking for it.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e, st) {
      AppLogger.error(
        'Failed to schedule daily verse notifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Cancels every notification this feature may have scheduled. Called
  /// on its own (not just via [scheduleDaily]) from opt-out paths -- the
  /// day-3 "Not now" answer, turning the practice layer off -- so it
  /// initializes the plugin itself and never throws into the caller.
  Future<void> cancelAll() async {
    try {
      await _ensureInitialized();
      for (var offset = 0; offset < _windowDays; offset++) {
        await _plugin.cancel(id: _baseNotificationId + offset);
      }
    } catch (e, st) {
      AppLogger.error(
        'Failed to cancel daily verse notifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<String?> _verseBodyForDate(DateTime date, List<int> sortedIds) async {
    try {
      final songIndex = verseSongIdForDate(date, sortedIds.length);
      final song = await _db.getSongById(sortedIds[songIndex]);
      if (song == null || song.lyricsList.isEmpty) return null;
      return song.lyricsList.first;
    } catch (e, st) {
      AppLogger.error(
        'Failed to build notification body',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  /// The notification's title, localized to the devotee's chosen UI
  /// language -- unlike the verse body (always Tamil scripture), the title
  /// is UI framing and follows `LanguageProvider` the same way
  /// `todaysHymn` does elsewhere in the app. There is no `BuildContext`
  /// here (scheduling can happen outside a widget tree), so the language
  /// pref is read directly from `SharedPreferences` -- the same value
  /// `LanguageProvider` itself persists to and loads from -- and the
  /// matching generated localization class is constructed directly rather
  /// than resolved via `AppLocalizations.of(context)`.
  Future<String> _resolveNotificationTitle() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(AppConstants.languagePrefsKey);
      final AppLocalizations l10n = languageCode == 'en'
          ? AppLocalizationsEn()
          : AppLocalizationsTa();
      return l10n.notificationTitle;
    } catch (e, st) {
      AppLogger.error(
        'Failed to resolve notification title; falling back to Tamil',
        error: e,
        stackTrace: st,
      );
      return AppLocalizationsTa().notificationTitle;
    }
  }
}
