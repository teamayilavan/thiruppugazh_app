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

  List<tz.TZDateTime> times(
    tz.TZDateTime now, {
    bool Function(DateTime)? hasPractice,
  }) => ReminderNotificationService.practiceFireTimes(
    kolkata,
    seven,
    now,
    hasPractice: hasPractice ?? (_) => true,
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

  test('days with nothing to practise get no reminder', () {
    final fire = times(
      tz.TZDateTime(kolkata, 2027, 1, 10, 9),
      hasPractice: (at) => !at.isBefore(DateTime(2027, 2, 3)),
    );
    expect(fire.first, tz.TZDateTime(kolkata, 2027, 2, 3, 19));
    expect(fire.length, ReminderNotificationService.practiceDays);
  });

  test('nothing to practise for months: nothing is scheduled', () {
    expect(
      times(tz.TZDateTime(kolkata, 2027, 1, 10, 9), hasPractice: (_) => false),
      isEmpty,
    );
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
