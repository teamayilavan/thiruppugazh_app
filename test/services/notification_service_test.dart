import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/services/notification_service.dart';

/// Only the two pure, dependency-free decision functions are unit-tested
/// here: [shouldOfferNotificationIntro] (the day-3 ask) and
/// [shouldTopUpNotificationSchedule] (whether an app-open should
/// reschedule -- gated on the devotee's persisted opt-in answer, not just
/// ambient OS permission state). Actual OS notification scheduling
/// (`NotificationService.scheduleDaily`) goes through the
/// `flutter_local_notifications` plugin channel and isn't meaningfully
/// testable without a real platform; per the task brief, no test double is
/// built for that plugin call.
void main() {
  group('shouldOfferNotificationIntro', () {
    test('false while the practice layer is off, even past day 3', () {
      expect(
        shouldOfferNotificationIntro(
          practiceEnabled: false,
          notifyAsked: false,
          daysSinceFirstRun: 10,
        ),
        isFalse,
      );
    });

    test('false once already asked, even if never answered "yes"', () {
      expect(
        shouldOfferNotificationIntro(
          practiceEnabled: true,
          notifyAsked: true,
          daysSinceFirstRun: 30,
        ),
        isFalse,
      );
    });

    test('false before day 3', () {
      expect(
        shouldOfferNotificationIntro(
          practiceEnabled: true,
          notifyAsked: false,
          daysSinceFirstRun: 2,
        ),
        isFalse,
      );
    });

    test('true exactly at day 3, enabled, and not yet asked', () {
      expect(
        shouldOfferNotificationIntro(
          practiceEnabled: true,
          notifyAsked: false,
          daysSinceFirstRun: 3,
        ),
        isTrue,
      );
    });

    test('stays true well past day 3', () {
      expect(
        shouldOfferNotificationIntro(
          practiceEnabled: true,
          notifyAsked: false,
          daysSinceFirstRun: 365,
        ),
        isTrue,
      );
    });
  });

  group('shouldTopUpNotificationSchedule', () {
    test('true only when all three conditions hold', () {
      expect(
        shouldTopUpNotificationSchedule(
          practiceEnabled: true,
          notifyOptedIn: true,
          osAllowsNotifications: true,
        ),
        isTrue,
      );
    });

    test('false when the OS reports notifications enabled but the devotee '
        'never opted in -- the exact pre-Android-13 false-positive this '
        'exists to prevent', () {
      expect(
        shouldTopUpNotificationSchedule(
          practiceEnabled: true,
          notifyOptedIn: false,
          osAllowsNotifications: true,
        ),
        isFalse,
      );
    });

    test('false when the devotee opted in but the OS denies it', () {
      expect(
        shouldTopUpNotificationSchedule(
          practiceEnabled: true,
          notifyOptedIn: true,
          osAllowsNotifications: false,
        ),
        isFalse,
      );
    });

    test('false when the practice layer itself is off', () {
      expect(
        shouldTopUpNotificationSchedule(
          practiceEnabled: false,
          notifyOptedIn: true,
          osAllowsNotifications: true,
        ),
        isFalse,
      );
    });

    test('false when nothing holds', () {
      expect(
        shouldTopUpNotificationSchedule(
          practiceEnabled: false,
          notifyOptedIn: false,
          osAllowsNotifications: false,
        ),
        isFalse,
      );
    });
  });
}
