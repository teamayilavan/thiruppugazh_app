/// Calendar days as `YYYY-MM-DD` strings in the device's local time. They sort
/// as text, and a verse due on a day is due all of that day.
library;

final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

String dateKey(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) {
  final match = _pattern.firstMatch(key);
  if (match != null) {
    final date = DateTime(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    // DateTime rolls 30 February over into March; refuse that.
    if (dateKey(date) == key) return date;
  }
  throw FormatException('Not a date', key);
}

/// Practice before this hour still belongs to the day before, so a verse
/// learned late at night is not due again a few minutes later.
const int learningDayStartHour = 3;

/// The day practice done at [local] counts towards.
String learningDay(DateTime local) => dateKey(
  DateTime(
    local.year,
    local.month,
    local.day,
    local.hour - learningDayStartHour,
  ),
);

/// How long after [local] the next learning day begins.
Duration untilNextLearningDay(DateTime local) => DateTime(
  local.year,
  local.month,
  local.hour < learningDayStartHour ? local.day : local.day + 1,
  learningDayStartHour,
).difference(local);

/// Adds calendar days, so a clock change never shifts the date.
String addDays(String key, int days) {
  final date = parseDateKey(key);
  return dateKey(DateTime(date.year, date.month, date.day + days));
}

bool isValidDateKey(Object? value) {
  if (value is! String) return false;
  try {
    parseDateKey(value);
    return true;
  } on FormatException {
    return false;
  }
}
