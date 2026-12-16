import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/utils/local_date.dart';

void main() {
  test('uses the local calendar day', () {
    expect(dateKey(DateTime(2027, 1, 5, 23, 59)), '2027-01-05');
  });

  test('adds calendar days across month, year and leap day', () {
    expect(addDays('2027-12-31', 1), '2028-01-01');
    expect(addDays('2028-02-28', 1), '2028-02-29');
    expect(addDays('2027-03-01', -1), '2027-02-28');
    expect(addDays('2027-03-01', 60), '2027-04-30');
  });

  test('rejects anything that is not a real date', () {
    expect(isValidDateKey('2027-01-05'), isTrue);
    for (final bad in ['2027-02-30', '2027-1-5', '05-01-2027', '', null, 5]) {
      expect(isValidDateKey(bad), isFalse, reason: '$bad');
    }
    expect(() => parseDateKey('nope'), throwsFormatException);
  });

  test('the learning day turns at 3 in the morning', () {
    expect(learningDay(DateTime(2027, 1, 11, 2, 59)), '2027-01-10');
    expect(learningDay(DateTime(2027, 1, 11, 3)), '2027-01-11');
    expect(learningDay(DateTime(2027, 3, 1, 0, 30)), '2027-02-28');
  });
}
