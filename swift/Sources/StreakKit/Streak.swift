public struct StreakResult: Equatable {
    public let current: Int
    public let longest: Int
}

public enum Streak {
    /// Computes the current and longest streak. See SPEC.md at the repository root.
    public static func compute(completions: [String], today: String) throws -> StreakResult {
        let todayNumber = try DayNumber.parse(today)
        var days = Set<Int>()
        for text in completions {
            let n = try DayNumber.parse(text)
            if n <= todayNumber { days.insert(n) }
        }
        return StreakResult(current: current(days, today: todayNumber), longest: longest(days))
    }

    private static func current(_ days: Set<Int>, today: Int) -> Int {
        var cursor = days.contains(today) ? today : today - 1
        var count = 0
        while days.contains(cursor) {
            count += 1
            cursor -= 1
        }
        return count
    }

    private static func longest(_ days: Set<Int>) -> Int {
        var best = 0
        for start in days where !days.contains(start - 1) {
            var length = 1
            while days.contains(start + length) { length += 1 }
            best = max(best, length)
        }
        return best
    }
}
