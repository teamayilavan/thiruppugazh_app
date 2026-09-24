/// Offline, bundled Tamil devotional calendar lookup (T8). No DB access, no
/// network access, no formula -- Tamil festival dates are lunisolar and
/// **cannot** be derived from Gregorian-calendar arithmetic. Every date
/// below was looked up individually from drikpanchang.com (a widely used
/// Panchangam/Hindu-calendar reference site), for Chennai, Tamil Nadu,
/// India (`geoname-id=1264527`), retrieved 2026-09-24. Tuesday is the one
/// exception -- a plain [DateTime.weekday] check, no lookup needed.
///
/// ## Sources (retrieved 2026-09-24)
///
/// - Skanda Sashti (the annual Soorasamharam at Tiruchendur, the sixth day
///   of Shukla Paksha in the Hindu month Kartika):
///   `https://www.drikpanchang.com/festivals/soorasamharam/soorasamharam-date-time.html?geoname-id=1264527&year=YYYY`
/// - Thai Poosam:
///   `https://www.drikpanchang.com/festivals/thaipusam/tamil-thaipusam-date.html?geoname-id=1264527&year=YYYY`
/// - Vaikasi Visakam:
///   `https://www.drikpanchang.com/festivals/vaikasi-visakam/vaikasi-visakam-date-time.html?geoname-id=1264527&year=YYYY`
/// - Karthigai Deepam (cross-checked against both its own dedicated page
///   and the Masik Karthigai table below -- the two agreed for every year):
///   `https://www.drikpanchang.com/festivals/karthigai-deepam/karthigai-deepam-date-time.html?geoname-id=1264527&year=YYYY`
/// - Monthly Karthigai nakshatram (Masik Karthigai -- every date the Moon
///   transits Krittika nakshatra, roughly monthly):
///   `https://www.drikpanchang.com/vrats/masik-karthigai-dates.html?geoname-id=1264527&year=YYYY`
///
/// All five were verified for every year 2026 through 2036 -- the full
/// range the plan asks for. Nothing was omitted for lack of a reliable
/// source this time; if a future edit extends the table past 2036 and a
/// year can't be verified from a source this trustworthy, leave it out
/// rather than estimate it (see [festivalFor]'s doc).
///
/// ## Karthigai Deepam vs. the monthly nakshatram
///
/// Karthigai Deepam is *not* a separate event from the monthly Karthigai
/// (Krittika) nakshatram -- it *is* the specific occurrence of that same
/// monthly nakshatram that falls in the Tamil month of Kārthikai (roughly
/// November/December), the occurrence when Krittika nakshatra coincides
/// with Pournami (full moon) in that month. [_karthigaiDeepamDates] and
/// [_karthigaiNakshatramDates] are disjoint sets for exactly this reason:
/// every date in the bundled Masik Karthigai table that coincides with a
/// [_karthigaiDeepamDates] entry was left out of
/// [_karthigaiNakshatramDates], so [festivalFor] can never return both
/// names for the same date -- see the precedence order there.
library;

/// One bundled devotional-calendar entry [FestivalService.festivalFor] can
/// resolve a date to. No per-festival color or icon is implied by this
/// type -- standing rule 9: one consistent, muted style for the line
/// regardless of which one it names.
enum Festival {
  skandaSashti,
  thaiPoosam,
  vaikasiVisakam,
  karthigaiDeepam,
  karthigaiNakshatram,
  tuesday,
}

/// Pure, dependency-free festival-resolution logic (T8). No DB access, no
/// network access, no widget/localization dependency -- mirrors the
/// `daily_selection_service.dart` / `milestone_service.dart` pattern:
/// fully unit-testable, deterministic, offline.
class FestivalService {
  const FestivalService._();

  /// The festival/day name that applies to [date], or `null` if none does.
  /// Only ever looks at [date]'s year/month/day -- time-of-day is ignored.
  ///
  /// Precedence when more than one thing is true of the same date (most
  /// specific first, since a named festival is always more informative
  /// than a generic label):
  ///
  ///  1. [Festival.karthigaiDeepam] -- the one specific November/December
  ///     occurrence of the monthly Karthigai nakshatram, checked first so
  ///     it is never also reported as (2).
  ///  2. [Festival.skandaSashti], [Festival.thaiPoosam],
  ///     [Festival.vaikasiVisakam] -- the other three annual festivals
  ///     (mutually exclusive by construction; they fall in different
  ///     months every year in the source data).
  ///  3. [Festival.karthigaiNakshatram] -- the eleven (occasionally twelve,
  ///     since the lunar nakshatra cycle doesn't divide evenly into a
  ///     year) other monthly occurrences.
  ///  4. [Festival.tuesday] -- checked last: a plain day-of-week fact, the
  ///     least specific of the six, so any bundled festival date always
  ///     wins over "it's also a Tuesday".
  ///
  /// Returns `null` for any date outside the bundled 2026-2036 table (or
  /// simply an ordinary day within it) -- deliberately: "if the table runs
  /// out, the card shows no festival line -- it never shows a wrong date."
  static Festival? festivalFor(DateTime date) {
    final key = _dateKey(date);
    if (_karthigaiDeepamDates.contains(key)) return Festival.karthigaiDeepam;
    if (_skandaSashtiDates.contains(key)) return Festival.skandaSashti;
    if (_thaiPoosamDates.contains(key)) return Festival.thaiPoosam;
    if (_vaikasiVisakamDates.contains(key)) return Festival.vaikasiVisakam;
    if (_karthigaiNakshatramDates.contains(key)) {
      return Festival.karthigaiNakshatram;
    }
    if (date.weekday == DateTime.tuesday) return Festival.tuesday;
    return null;
  }

  /// `YYYY-MM-DD`, a stable key independent of [DateTime.hashCode]/`==`
  /// (which also compare time-of-day and UTC-vs-local).
  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Skanda Sashti (Soorasamharam), one per year, 2026-2036.
  static const Set<String> _skandaSashtiDates = {
    '2026-11-15',
    '2027-11-04',
    '2028-10-23',
    '2029-11-11',
    '2030-10-31',
    '2031-11-19',
    '2032-11-08',
    '2033-10-29',
    '2034-11-17',
    '2035-11-05',
    '2036-10-24',
  };

  /// Thai Poosam, one per year, 2026-2036.
  static const Set<String> _thaiPoosamDates = {
    '2026-02-01',
    '2027-01-22',
    '2028-02-09',
    '2029-01-30',
    '2030-01-19',
    '2031-02-06',
    '2032-01-27',
    '2033-01-16',
    '2034-02-03',
    '2035-01-23',
    '2036-02-11',
  };

  /// Vaikasi Visakam, one per year, 2026-2036.
  static const Set<String> _vaikasiVisakamDates = {
    '2026-05-30',
    '2027-05-20',
    '2028-06-05',
    '2029-05-27',
    '2030-06-13',
    '2031-06-04',
    '2032-05-24',
    '2033-06-10',
    '2034-05-31',
    '2035-05-21',
    '2036-06-07',
  };

  /// Karthigai Deepam -- the one significant occurrence of the monthly
  /// Karthigai nakshatram per year (see the class doc), 2026-2036.
  static const Set<String> _karthigaiDeepamDates = {
    '2026-11-24',
    '2027-12-11',
    '2028-12-01',
    '2029-11-20',
    '2030-12-08',
    '2031-11-28',
    '2032-12-14',
    '2033-12-05',
    '2034-11-25',
    '2035-12-13',
    '2036-12-02',
  };

  /// The other, non-Deepam occurrences of the monthly Karthigai
  /// (Krittika) nakshatram, 2026-2036 -- eleven to thirteen per year since
  /// the ~27.3-day sidereal nakshatra cycle doesn't divide evenly into a
  /// calendar year. Deliberately excludes every date already in
  /// [_karthigaiDeepamDates] (verified disjoint against that table for
  /// every year above) so [festivalFor] never has to choose between the
  /// two names for the same date.
  static const Set<String> _karthigaiNakshatramDates = {
    // 2026
    '2026-01-27', '2026-02-23', '2026-03-23', '2026-04-19', '2026-05-16',
    '2026-06-13', '2026-07-10', '2026-08-07', '2026-09-03', '2026-09-30',
    '2026-10-27', '2026-12-21',
    // 2027
    '2027-01-18', '2027-02-14', '2027-03-13', '2027-04-09', '2027-05-07',
    '2027-06-03', '2027-07-01', '2027-07-28', '2027-08-24', '2027-09-21',
    '2027-10-18', '2027-11-14',
    // 2028
    '2028-01-08', '2028-02-04', '2028-03-03', '2028-03-30', '2028-04-26',
    '2028-05-23', '2028-06-20', '2028-07-17', '2028-08-13', '2028-09-10',
    '2028-10-07', '2028-11-03', '2028-12-28',
    // 2029
    '2029-01-24', '2029-02-21', '2029-03-20', '2029-04-16', '2029-05-13',
    '2029-06-10', '2029-07-07', '2029-08-03', '2029-08-31', '2029-09-27',
    '2029-10-24', '2029-12-18',
    // 2030
    '2030-01-14', '2030-02-10', '2030-03-10', '2030-04-06', '2030-05-03',
    '2030-05-31', '2030-06-27', '2030-07-24', '2030-08-20', '2030-09-17',
    '2030-10-14', '2030-11-10',
    // 2031
    '2031-01-04', '2031-01-31', '2031-02-28', '2031-03-27', '2031-04-23',
    '2031-05-21', '2031-06-17', '2031-07-14', '2031-08-10', '2031-09-07',
    '2031-10-04', '2031-10-31', '2031-12-25',
    // 2032
    '2032-01-21', '2032-02-17', '2032-03-16', '2032-04-12', '2032-05-10',
    '2032-06-06', '2032-07-03', '2032-07-30', '2032-08-27', '2032-09-23',
    '2032-10-21', '2032-11-17',
    // 2033
    '2033-01-11', '2033-02-07', '2033-03-06', '2033-04-02', '2033-04-30',
    '2033-05-27', '2033-06-24', '2033-07-21', '2033-08-17', '2033-09-13',
    '2033-10-11', '2033-11-07',
    // 2034
    '2034-01-01', '2034-01-28', '2034-02-25', '2034-03-24', '2034-04-20',
    '2034-05-18', '2034-06-14', '2034-07-11', '2034-08-08', '2034-09-04',
    '2034-10-01', '2034-10-29', '2034-12-23',
    // 2035
    '2035-01-19', '2035-02-15', '2035-03-14', '2035-04-11', '2035-05-08',
    '2035-06-04', '2035-07-02', '2035-07-29', '2035-08-25', '2035-09-22',
    '2035-10-19', '2035-11-15',
    // 2036
    '2036-01-09', '2036-02-06', '2036-03-04', '2036-03-31', '2036-04-27',
    '2036-05-25', '2036-06-21', '2036-07-19', '2036-08-15', '2036-09-11',
    '2036-10-08', '2036-11-05', '2036-12-29',
  };
}
