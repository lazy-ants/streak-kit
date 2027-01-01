public struct StreakResult: Equatable, Sendable {
    public let current: Int
    public let longest: Int
    /// The current streak is alive, but `today` is not completed yet.
    public let atRisk: Bool

    public init(current: Int, longest: Int, atRisk: Bool = false) {
        self.current = current
        self.longest = longest
        self.atRisk = atRisk
    }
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
        let run = current(days, today: todayNumber)
        return StreakResult(current: run, longest: longest(days), atRisk: run > 0 && !days.contains(todayNumber))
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
