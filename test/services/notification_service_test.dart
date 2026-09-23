import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/services/notification_service.dart';

/// Only [shouldOfferNotificationIntro] is unit-tested here -- it is the
/// one pure, dependency-free piece of T2.2's day-3 notification ask.
/// Actual OS notification scheduling (`NotificationService.scheduleDaily`)
/// goes through the `flutter_local_notifications` plugin channel and isn't
/// meaningfully testable without a real platform; per the task brief, no
/// test double is built for that plugin call.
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
}
