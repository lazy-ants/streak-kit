import XCTest
@testable import StreakKit

final class StreakTests: XCTestCase {
    private func check(_ completions: [String], today: String = "2026-03-10",
                       current: Int, longest: Int, atRisk: Bool = false,
                       line: UInt = #line) throws {
        let r = try Streak.compute(completions: completions, today: today)
        XCTAssertEqual(r, StreakResult(current: current, longest: longest, atRisk: atRisk), line: line)
    }

    func testNoCompletions() throws { try check([], current: 0, longest: 0) }
    func testOnlyToday() throws { try check(["2026-03-10"], current: 1, longest: 1) }
    func testRunEndingToday() throws {
        try check(["2026-03-08", "2026-03-09", "2026-03-10"], current: 3, longest: 3)
    }
    func testTodayNotDoneYetKeepsStreak() throws {
        try check(["2026-03-08", "2026-03-09"], current: 2, longest: 2, atRisk: true)
    }
    func testGapYesterdayResetsCurrent() throws {
        try check(["2026-03-07", "2026-03-08"], current: 0, longest: 2)
    }
    func testLongestDiffersFromCurrent() throws {
        try check(["2026-03-01", "2026-03-02", "2026-03-03", "2026-03-09", "2026-03-10"],
                  current: 2, longest: 3)
    }
    func testDuplicatesIgnored() throws {
        try check(["2026-03-10", "2026-03-10", "2026-03-09"], current: 2, longest: 2)
    }
    func testFutureDaysIgnored() throws { try check(["2026-03-11"], current: 0, longest: 0) }
    func testLeapYear() throws {
        try check(["2024-02-28", "2024-02-29", "2024-03-01"], today: "2024-03-01", current: 3, longest: 3)
    }
    func testYearBoundary() throws {
        try check(["2025-12-31", "2026-01-01"], today: "2026-01-01", current: 2, longest: 2)
    }

    func testInvalidDatesThrow() {
        for bad in ["2026-13-01", "2026-02-30", "2025-02-29", "26-03-10", "2026/03/10", "", "2026-3-1",
                    "+026-03-10", "2026-+3-10", "2026-03-+9", "٢٠٢٦-٠٣-١٠"] {
            XCTAssertThrowsError(try Streak.compute(completions: [bad], today: "2026-03-10"), bad) {
                XCTAssertEqual($0 as? StreakError, .invalidDate(bad))
            }
        }
    }

    func testIsoDayDependsOnTheTimeZone() throws {
        let instant = Date(timeIntervalSince1970: 1_773_185_400)  // 2026-03-10T23:30:00Z
        let zones = [("UTC", "2026-03-10"), ("Asia/Tokyo", "2026-03-11"), ("America/New_York", "2026-03-10")]
        for (id, day) in zones {
            XCTAssertEqual(Streak.isoDay(instant, in: try XCTUnwrap(TimeZone(identifier: id))), day, id)
        }
    }

    func testIsoDayPadsAndCanBeParsed() throws {
        let utc = try XCTUnwrap(TimeZone(identifier: "UTC"))
        XCTAssertEqual(Streak.isoDay(Date(timeIntervalSince1970: 0), in: utc), "1970-01-01")
        XCTAssertEqual(try DayNumber.parse(Streak.isoDay(Date(timeIntervalSince1970: 86_400), in: utc)), 1)
    }
}
