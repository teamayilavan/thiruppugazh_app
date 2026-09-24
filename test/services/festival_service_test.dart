import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/services/festival_service.dart';

void main() {
  group('festivalFor', () {
    test(
      'resolves Thai Poosam 2027 (required verify case) to Jan 22, 2027',
      () {
        // Verified against drikpanchang.com's dedicated Thaipusam page for
        // Chennai, retrieved 2026-09-24 -- see festival_service.dart's
        // class doc for the full source list.
        final result = FestivalService.festivalFor(DateTime(2027, 1, 22));
        expect(result, Festival.thaiPoosam);
      },
    );

    test('resolves Thai Poosam 2026 to Feb 1, 2026', () {
      expect(
        FestivalService.festivalFor(DateTime(2026, 2, 1)),
        Festival.thaiPoosam,
      );
    });

    test('resolves Skanda Sashti (Soorasamharam) 2026 to Nov 15, 2026', () {
      expect(
        FestivalService.festivalFor(DateTime(2026, 11, 15)),
        Festival.skandaSashti,
      );
    });

    test('resolves Vaikasi Visakam 2026 to May 30, 2026', () {
      expect(
        FestivalService.festivalFor(DateTime(2026, 5, 30)),
        Festival.vaikasiVisakam,
      );
    });

    test('Karthigai Deepam precedence: Nov 24, 2026 resolves to '
        'karthigaiDeepam, never the generic karthigaiNakshatram label', () {
      final result = FestivalService.festivalFor(DateTime(2026, 11, 24));
      expect(result, Festival.karthigaiDeepam);
      expect(result, isNot(Festival.karthigaiNakshatram));
    });

    test('a non-Deepam monthly Karthigai occurrence resolves to the generic '
        'karthigaiNakshatram label', () {
      // Jan 27, 2026 -- a Masik Karthigai date from the same year as the
      // Nov 24 Karthigai Deepam above, but not the Deepam occurrence.
      expect(
        FestivalService.festivalFor(DateTime(2026, 1, 27)),
        Festival.karthigaiNakshatram,
      );
    });

    test('a plain Tuesday with no bundled festival resolves to tuesday', () {
      // Sep 29, 2026 is a Tuesday and not in any bundled festival set.
      final date = DateTime(2026, 9, 29);
      expect(date.weekday, DateTime.tuesday);
      expect(FestivalService.festivalFor(date), Festival.tuesday);
    });

    test('a named festival that also happens to fall on a Tuesday resolves '
        'to the named festival, not tuesday', () {
      // Karthigai Deepam 2026 (Nov 24) is a Tuesday.
      final date = DateTime(2026, 11, 24);
      expect(date.weekday, DateTime.tuesday);
      expect(FestivalService.festivalFor(date), Festival.karthigaiDeepam);
    });

    test(
      'an ordinary day with no festival and not a Tuesday resolves to null',
      () {
        // Sep 28, 2026 is a Monday, not in any bundled set.
        final date = DateTime(2026, 9, 28);
        expect(date.weekday, isNot(DateTime.tuesday));
        expect(FestivalService.festivalFor(date), isNull);
      },
    );

    test('ignores time-of-day -- only year/month/day are compared', () {
      final withTime = DateTime(2027, 1, 22, 23, 59, 59);
      expect(FestivalService.festivalFor(withTime), Festival.thaiPoosam);
    });

    test(
      'a date outside the bundled 2026-2036 table returns null, never a guess',
      () {
        // 2037 is deliberately not in the bundled table -- the plan requires
        // no festival line rather than an estimated one once the table runs
        // out. 2037-02-01 is chosen because it exactly matches 2026's Thai
        // Poosam calendar date, so this also guards against a bug that
        // matched on month/day alone while ignoring the year.
        expect(FestivalService.festivalFor(DateTime(2037, 2, 1)), isNull);
      },
    );

    test('every bundled year (2026-2036) resolves at least one festival', () {
      // Confirms the table wasn't accidentally left empty for a year --
      // does not itself re-verify the dates (that's the point of the
      // fixed-date tests above), just that each year is represented.
      for (var year = 2026; year <= 2036; year++) {
        final resolved = List.generate(365, (i) {
          final date = DateTime(year, 1, 1).add(Duration(days: i));
          return date.year == year ? FestivalService.festivalFor(date) : null;
        }).where((f) => f != null && f != Festival.tuesday);
        expect(
          resolved,
          isNotEmpty,
          reason: '$year should have at least one named festival',
        );
      }
    });
  });
}
