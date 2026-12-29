# Streak specification

All three implementations (Swift, Dart, Kotlin) follow this contract and share the same test cases.

**Input:** a list of completion days as ISO dates (`YYYY-MM-DD`) and a `today` date.

**Rules**

1. Duplicates are ignored. Days after `today` are ignored.
2. `longest` is the maximum run of consecutive calendar days.
3. `current` is the run that ends on `today`. If `today` is not completed yet, the run ending
   *yesterday* still counts (the day is not over), otherwise `current` is `0`.
4. `atRisk` is true when `current` is above `0` and `today` is not completed yet (in the cases
   below: only number 4).
5. A date is exactly four, two and two ASCII digits joined by `-`, and a day that exists. Anything
   else, signs and non-ASCII digits included, is an error (Swift: `StreakError.invalidDate`, Dart: `FormatException`,
   Kotlin: `IllegalArgumentException`).

Dates are handled as day numbers computed with the civil-from-days algorithm, so results do not
depend on the device time zone or DST.

**Making a day string:** `isoDay` turns an instant into `YYYY-MM-DD` as seen on a wall clock in the
chosen time zone (the device's by default). It always uses the Gregorian calendar and ASCII digits,
whatever calendar or numerals the user has selected.

**Reference cases** (`today = 2026-03-10` unless noted)

| # | Completions | current | longest |
|---|---|---|---|
| 1 | *(none)* | 0 | 0 |
| 2 | 2026-03-10 | 1 | 1 |
| 3 | 03-08, 03-09, 03-10 | 3 | 3 |
| 4 | 03-08, 03-09 (today not done yet) | 2 | 2 |
| 5 | 03-07, 03-08 (gap yesterday) | 0 | 2 |
| 6 | 03-01..03-03, 03-09, 03-10 | 2 | 3 |
| 7 | 03-10, 03-10, 03-09 (duplicates) | 2 | 2 |
| 8 | 03-11 (future) | 0 | 0 |
| 9 | 2024-02-28, 2024-02-29, 2024-03-01 with today = 2024-03-01 (leap year) | 3 | 3 |
| 10 | 2025-12-31, 2026-01-01 with today = 2026-01-01 (year boundary) | 2 | 2 |
