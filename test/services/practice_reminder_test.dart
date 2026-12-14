import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/services/reminder_notification_service.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tzdata.initializeTimeZones();
  final kolkata = tz.getLocation('Asia/Kolkata');
  const seven = TimeOfDay(hour: 19, minute: 0);

  List<tz.TZDateTime> times(tz.TZDateTime now, {bool skipToday = false}) =>
      ReminderNotificationService.practiceFireTimes(
        kolkata,
        seven,
        now,
        skipToday: skipToday,
      );

  test('a week of practice reminders, starting today', () {
    final now = tz.TZDateTime(kolkata, 2027, 1, 10, 9);
    final fire = times(now);
    expect(fire.length, ReminderNotificationService.practiceDays);
    expect(fire.first, tz.TZDateTime(kolkata, 2027, 1, 10, 19));
    expect(fire.last, tz.TZDateTime(kolkata, 2027, 1, 16, 19));
  });

  test('past the time today, the week starts tomorrow', () {
    final fire = times(tz.TZDateTime(kolkata, 2027, 1, 10, 20));
    expect(fire.first, tz.TZDateTime(kolkata, 2027, 1, 11, 19));
    expect(fire.length, ReminderNotificationService.practiceDays);
  });

  test('practised today: no reminder today', () {
    final fire = times(tz.TZDateTime(kolkata, 2027, 1, 10, 9), skipToday: true);
    expect(fire.first, tz.TZDateTime(kolkata, 2027, 1, 11, 19));
  });

  test('a practice reminder is told apart from the daily one', () {
    NotificationResponse tap(int id) => NotificationResponse(
      notificationResponseType: NotificationResponseType.selectedNotification,
      id: id,
    );
    const first = ReminderNotificationService.practiceIdBase;
    expect(ReminderNotificationService.isPracticeResponse(tap(first)), isTrue);
    expect(
      ReminderNotificationService.isPracticeResponse(
        tap(first + ReminderNotificationService.practiceDays - 1),
      ),
      isTrue,
    );
    expect(ReminderNotificationService.isPracticeResponse(tap(8000)), isFalse);
    expect(ReminderNotificationService.isReminderResponse(tap(first)), isFalse);
    expect(ReminderNotificationService.isPracticeResponse(null), isFalse);
  });
}
