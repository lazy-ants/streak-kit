import Foundation

public enum StreakError: Error, Equatable {
    case invalidDate(String)
}

/// Converts `YYYY-MM-DD` to a day number (days since 1970-01-01) using the
/// civil-from-days algorithm, so results never depend on the time zone.
enum DayNumber {
    static func parse(_ text: String) throws -> Int {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        // `Int` also accepts a leading "+", so "+026" would pass for a year.
        guard parts.count == 3,
              parts.allSatisfy({ $0.utf8.allSatisfy { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) } }),
              parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
              (1...12).contains(m), (1...daysIn(month: m, year: y)).contains(d)
        else { throw StreakError.invalidDate(text) }
        return daysFromCivil(year: y, month: m, day: d)
    }

    static func isLeap(_ y: Int) -> Bool { (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 }

    static func daysIn(month m: Int, year y: Int) -> Int {
        switch m {
        case 2: return isLeap(y) ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    // Howard Hinnant's days_from_civil.
    static func daysFromCivil(year: Int, month: Int, day: Int) -> Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146097 + doe - 719468
    }
}
