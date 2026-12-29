import 'package:streak_kit/streak_kit.dart';
import 'package:test/test.dart';

void main() {
  void check(List<String> completions,
      {String today = '2026-03-10',
      required int current,
      required int longest,
      bool atRisk = false}) {
    expect(computeStreak(completions, today: today),
        StreakResult(current: current, longest: longest, atRisk: atRisk));
  }

  test('no completions', () => check([], current: 0, longest: 0));
  test('only today', () => check(['2026-03-10'], current: 1, longest: 1));
  test(
      'run ending today',
      () => check(['2026-03-08', '2026-03-09', '2026-03-10'],
          current: 3, longest: 3));
  test('today not done yet keeps the streak',
      () => check(['2026-03-08', '2026-03-09'],
          current: 2, longest: 2, atRisk: true));
  test('gap yesterday resets current',
      () => check(['2026-03-07', '2026-03-08'], current: 0, longest: 2));
  test('longest differs from current', () {
    check(
        ['2026-03-01', '2026-03-02', '2026-03-03', '2026-03-09', '2026-03-10'],
        current: 2, longest: 3);
  });
  test(
      'duplicates ignored',
      () => check(['2026-03-10', '2026-03-10', '2026-03-09'],
          current: 2, longest: 2));
  test('future days ignored',
      () => check(['2026-03-11'], current: 0, longest: 0));
  test('leap year', () {
    check(['2024-02-28', '2024-02-29', '2024-03-01'],
        today: '2024-03-01', current: 3, longest: 3);
  });
  test('year boundary', () {
    check(['2025-12-31', '2026-01-01'],
        today: '2026-01-01', current: 2, longest: 2);
  });

  test('invalid dates throw FormatException', () {
    for (final bad in [
      '2026-13-01',
      '2026-02-30',
      '2025-02-29',
      '26-03-10',
      '2026/03/10',
      '',
      '2026-3-1',
      '+026-03-10',
      '2026-+3-10',
      '2026-03-+9',
      '٢٠٢٦-٠٣-١٠'
    ]) {
      expect(() => computeStreak([bad], today: '2026-03-10'),
          throwsFormatException,
          reason: bad);
    }
  });

  test('isoDay reads the date in its own zone', () {
    expect(isoDay(DateTime.utc(2026, 3, 10, 23, 30)), '2026-03-10');
    expect(isoDay(DateTime(2026, 3, 10, 23, 30)), '2026-03-10');
    expect(isoDay(DateTime(2026, 3, 10)), '2026-03-10');
  });

  test('isoDay pads and can be parsed', () {
    expect(isoDay(DateTime.utc(1970, 1, 1)), '1970-01-01');
    expect(parseDay(isoDay(DateTime.utc(1970, 1, 2))), 1);
  });
}
