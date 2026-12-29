import Foundation

extension Streak {
    /// The `YYYY-MM-DD` day of `date` on a wall clock in `timeZone`.
    ///
    /// Always uses the Gregorian calendar and ASCII digits. A plain `DateFormatter` follows the
    /// user's settings, so with the Buddhist calendar it writes 2569 for 2026.
    public static func isoDay(_ date: Date, in timeZone: TimeZone = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }
}
