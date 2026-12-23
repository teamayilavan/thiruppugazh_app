import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// The full database, with the old aliases: many Android phones report India
// as Asia/Calcutta, which the 10-year subset leaves out.
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../utils/app_logger.dart';

/// Schedules the single opt-in daily reminder notification. Entirely
/// on-device: no network, no server. A single [zonedSchedule] call with
/// [DateTimeComponents.time] is enough for a true daily-repeating
/// notification -- unlike a per-day-unique-content reminder, this one's
/// text never changes, so there is no rolling window to maintain; the OS
/// itself repeats it every day at the chosen wall-clock time.
class ReminderNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'daily_reminder';
  static const String _channelName = 'Daily reminder';
  static const String _channelDescription =
      'A daily reminder to open Thiruppugazh, generated entirely on this '
      'device.';
  static const int _notificationId = 8000;

  /// The practice reminder: a week of one-off notifications, ids
  /// [practiceIdBase] to [practiceIdBase] + [practiceDays] - 1, on its own
  /// channel so it can be silenced apart from the daily reminder.
  static const int practiceIdBase = 8100;
  static const int practiceDays = 7;
  static const String _practiceChannelId = 'practice_reminder';
  static const String _practiceChannelName = 'Practice reminder';
  static const String _practiceChannelDescription =
      'A reminder to practise the verses you are learning, on days you have '
      'not practised yet. Generated entirely on this device.';

  bool _pluginInitialized = false;

  static final StreamController<void> _taps =
      StreamController<void>.broadcast();

  /// Fires when the user taps the daily reminder while the app is running (or
  /// in the background). A tap that launches the app is reported by
  /// [launchedFromReminder] instead.
  static Stream<void> get taps => _taps.stream;

  static final StreamController<void> _practiceTaps =
      StreamController<void>.broadcast();

  /// Fires when the user taps a practice reminder while the app is running.
  static Stream<void> get practiceTaps => _practiceTaps.stream;

  /// Whether [response] is for a practice reminder.
  @visibleForTesting
  static bool isPracticeResponse(NotificationResponse? response) {
    final id = response?.id;
    return id != null &&
        id >= practiceIdBase &&
        id < practiceIdBase + practiceDays;
  }

  @visibleForTesting
  static void emitPracticeTapForTesting() => _practiceTaps.add(null);

  /// Whether [response] is for the daily reminder. It matches on the
  /// notification's id, so reminders scheduled by earlier versions (which
  /// carry no payload) count too.
  @visibleForTesting
  static bool isReminderResponse(NotificationResponse? response) =>
      response != null && response.id == _notificationId;

  @visibleForTesting
  static void emitTapForTesting() => _taps.add(null);

  static bool _launchChecked = false;
  static bool _practiceLaunchChecked = false;
  static Future<NotificationResponse?>? _launch;

  /// Replaceable in tests, where there is no notification plugin.
  @visibleForTesting
  static Future<bool> Function() launchCheck = _launchedFromReminderNative;

  /// Replaceable in tests, where there is no notification plugin.
  @visibleForTesting
  static Future<bool> Function() practiceLaunchCheck =
      _launchedFromPracticeNative;

  /// True once per run if the app was started by tapping the daily reminder.
  static Future<bool> launchedFromReminder() => launchCheck();

  /// True once per run if the app was started by tapping a practice reminder.
  static Future<bool> launchedFromPractice() => practiceLaunchCheck();

  static Future<bool> _launchedFromReminderNative() async {
    if (!Platform.isAndroid || _launchChecked) return false;
    _launchChecked = true;
    return isReminderResponse(await (_launch ??= _readLaunch()));
  }

  static Future<bool> _launchedFromPracticeNative() async {
    if (!Platform.isAndroid || _practiceLaunchChecked) return false;
    _practiceLaunchChecked = true;
    return isPracticeResponse(await (_launch ??= _readLaunch()));
  }

  /// The notification that started the app, if one did. Read once.
  static Future<NotificationResponse?> _readLaunch() async {
    try {
      final service = ReminderNotificationService();
      await service._ensureInitialized();
      final details = await service._plugin.getNotificationAppLaunchDetails();
      return details?.didNotificationLaunchApp == true
          ? details?.notificationResponse
          : null;
    } catch (e, st) {
      AppLogger.error(
        'Could not read the notification launch details',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  /// The device's time zone, so the reminder follows local daylight-saving
  /// changes. Falls back to UTC (the previous behaviour) if the zone can't
  /// be resolved.
  Future<tz.Location> _localLocation() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      return resolveLocation(info.identifier);
    } catch (e, st) {
      AppLogger.error(
        'Could not resolve the device time zone; using UTC',
        error: e,
        stackTrace: st,
      );
      return tz.UTC;
    }
  }

  /// The time-zone database entry for a device zone [identifier], including
  /// old aliases such as Asia/Calcutta. Throws if the zone is unknown.
  @visibleForTesting
  static tz.Location resolveLocation(String identifier) {
    tzdata.initializeTimeZones();
    return tz.getLocation(identifier);
  }

  /// The next moment [time] occurs on the wall clock of [location], after
  /// [now]. Built from calendar fields, so a daylight-saving change between
  /// now and then can't shift it.
  @visibleForTesting
  static tz.TZDateTime nextFireTime(
    tz.Location location,
    TimeOfDay time,
    tz.TZDateTime now,
  ) {
    var fireAt = tz.TZDateTime(
      location,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!fireAt.isAfter(now)) {
      fireAt = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day + 1,
        time.hour,
        time.minute,
      );
    }
    return fireAt;
  }

  Future<void> _ensureInitialized() async {
    if (_pluginInitialized) return;
    // Not the launcher mipmap: Android ignores color on status-bar icons
    // and renders anything but a plain alpha silhouette as a solid blob,
    // so this points at a dedicated white-on-transparent drawable instead
    // (cropped from the app's own vel emblem).
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_stat_reminder',
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (isReminderResponse(response)) _taps.add(null);
        if (isPracticeResponse(response)) _practiceTaps.add(null);
      },
    );
    _pluginInitialized = true;
  }

  /// Requests the OS notification permission. Must be called right after
  /// the devotee switches the reminder toggle on.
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

  /// Schedules the reminder to repeat every day at [time]. Cancels any
  /// previous schedule first, so this is safe to call again whenever the
  /// devotee changes the time.
  Future<void> scheduleDaily(
    TimeOfDay time, {
    required String title,
    required String body,
  }) async {
    await _ensureInitialized();
    await cancel();

    final location = await _localLocation();
    final fireAt = nextFireTime(location, time, tz.TZDateTime.now(location));

    try {
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: title,
        body: body,
        // Scheduled in the device's own zone: the daily repeat matches the
        // wall-clock time in that zone, so it stays put across daylight
        // saving changes.
        scheduledDate: fireAt,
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
        // Exact alarms need a separate, sensitive Android permission this
        // app doesn't request; a few minutes' slack for a daily reminder
        // is not worth asking for it.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to schedule daily reminder notification',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Cancels the reminder notification, if scheduled.
  Future<void> cancel() async {
    try {
      await _ensureInitialized();
      await _plugin.cancel(id: _notificationId);
    } catch (e, st) {
      AppLogger.error(
        'Failed to cancel daily reminder notification',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// How far ahead a day with practice is looked for.
  static const int practiceHorizonDays = 70;

  /// When the practice reminders fire: [time] on the next [practiceDays] days
  /// for which [hasPractice] holds, from today if [time] is still ahead.
  @visibleForTesting
  static List<tz.TZDateTime> practiceFireTimes(
    tz.Location location,
    TimeOfDay time,
    tz.TZDateTime now, {
    required bool Function(DateTime at) hasPractice,
  }) {
    final first = nextFireTime(location, time, now);
    final fire = <tz.TZDateTime>[];
    for (
      var i = 0;
      i < practiceHorizonDays && fire.length < practiceDays;
      i++
    ) {
      final at = tz.TZDateTime(
        location,
        first.year,
        first.month,
        first.day + i,
        time.hour,
        time.minute,
      );
      if (hasPractice(at)) fire.add(at);
    }
    return fire;
  }

  /// Schedules the practice reminders, replacing any scheduled before. The
  /// app calls this again whenever it opens or the learning changes. Returns
  /// false if they could not all be scheduled.
  Future<bool> schedulePractice(
    TimeOfDay time, {
    required bool Function(DateTime at) hasPractice,
    required String title,
    required String body,
  }) async {
    await cancelPractice();
    try {
      final location = await _localLocation();
      final fireAt = practiceFireTimes(
        location,
        time,
        tz.TZDateTime.now(location),
        hasPractice: hasPractice,
      );
      for (var i = 0; i < fireAt.length; i++) {
        await _plugin.zonedSchedule(
          id: practiceIdBase + i,
          title: title,
          body: body,
          scheduledDate: fireAt[i],
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _practiceChannelId,
              _practiceChannelName,
              channelDescription: _practiceChannelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      return true;
    } catch (e, st) {
      AppLogger.error(
        'Failed to schedule the practice reminders',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  /// Cancels every practice reminder.
  Future<void> cancelPractice() async {
    try {
      await _ensureInitialized();
      for (var i = 0; i < practiceDays; i++) {
        await _plugin.cancel(id: practiceIdBase + i);
      }
    } catch (e, st) {
      AppLogger.error(
        'Failed to cancel the practice reminders',
        error: e,
        stackTrace: st,
      );
    }
  }
}
