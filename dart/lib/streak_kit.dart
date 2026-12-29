/// Habit streak calculation. See SPEC.md at the repository root.
library;

/// Result of [computeStreak].
class StreakResult {
  const StreakResult(
      {required this.current, required this.longest, this.atRisk = false});

  final int current;
  final int longest;

  /// The current streak is alive, but `today` is not completed yet.
  final bool atRisk;

  @override
  bool operator ==(Object other) =>
      other is StreakResult &&
      other.current == current &&
      other.longest == longest &&
      other.atRisk == atRisk;

  @override
  int get hashCode => Object.hash(current, longest, atRisk);

  @override
  String toString() =>
      'StreakResult(current: $current, longest: $longest, atRisk: $atRisk)';
}

/// Computes the current and longest streak from ISO (`YYYY-MM-DD`) dates.
///
/// Throws [FormatException] for invalid dates.
StreakResult computeStreak(Iterable<String> completions,
    {required String today}) {
  final todayNumber = parseDay(today);
  final days = <int>{};
  for (final text in completions) {
    final n = parseDay(text);
    if (n <= todayNumber) days.add(n);
  }
  final run = _current(days, todayNumber);
  return StreakResult(
      current: run,
      longest: _longest(days),
      atRisk: run > 0 && !days.contains(todayNumber));
}

/// The `YYYY-MM-DD` day of [date], read in the zone the [DateTime] itself is in:
/// local for `DateTime.now()`, UTC for a UTC value (call `toLocal()` first if the
/// user's day is wanted).
String isoDay(DateTime date) {
  String pad(int value, int width) => value.toString().padLeft(width, '0');
  return '${pad(date.year, 4)}-${pad(date.month, 2)}-${pad(date.day, 2)}';
}

int _current(Set<int> days, int today) {
  var cursor = days.contains(today) ? today : today - 1;
  var count = 0;
  while (days.contains(cursor)) {
    count++;
    cursor--;
  }
  return count;
}

int _longest(Set<int> days) {
  var best = 0;
  for (final start in days) {
    if (days.contains(start - 1)) continue;
    var length = 1;
    while (days.contains(start + length)) {
      length++;
    }
    if (length > best) best = length;
  }
  return best;
}

final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Parses `YYYY-MM-DD` into days since 1970-01-01 (time-zone independent).
int parseDay(String text) {
  final m = _isoDate.firstMatch(text);
  if (m == null) throw FormatException('Invalid date', text);
  final y = int.parse(m[1]!);
  final mo = int.parse(m[2]!);
  final d = int.parse(m[3]!);
  if (mo < 1 || mo > 12 || d < 1 || d > _daysIn(mo, y)) {
    throw FormatException('Invalid date', text);
  }
  return _daysFromCivil(y, mo, d);
}

bool _isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

int _daysIn(int month, int year) {
  switch (month) {
    case 2:
      return _isLeap(year) ? 29 : 28;
    case 4:
    case 6:
    case 9:
    case 11:
      return 30;
    default:
      return 31;
  }
}

// Howard Hinnant's days_from_civil.
int _daysFromCivil(int year, int month, int day) {
  final y = month <= 2 ? year - 1 : year;
  final era = (y >= 0 ? y : y - 399) ~/ 400;
  final yoe = y - era * 400;
  final mp = (month + 9) % 12;
  final doy = (153 * mp + 2) ~/ 5 + day - 1;
  final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
  return era * 146097 + doe - 719468;
}
