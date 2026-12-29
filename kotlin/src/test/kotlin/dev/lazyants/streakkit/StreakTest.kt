package dev.lazyants.streakkit

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class StreakTest {
    private fun check(
        completions: List<String>,
        current: Int,
        longest: Int,
        today: String = "2026-03-10",
        atRisk: Boolean = false,
    ) = assertEquals(StreakResult(current, longest, atRisk), computeStreak(completions, today))

    @Test fun noCompletions() = check(emptyList(), 0, 0)
    @Test fun onlyToday() = check(listOf("2026-03-10"), 1, 1)
    @Test fun runEndingToday() = check(listOf("2026-03-08", "2026-03-09", "2026-03-10"), 3, 3)
    @Test fun todayNotDoneYetKeepsStreak() = check(listOf("2026-03-08", "2026-03-09"), 2, 2, atRisk = true)
    @Test fun gapYesterdayResetsCurrent() = check(listOf("2026-03-07", "2026-03-08"), 0, 2)

    @Test fun longestDiffersFromCurrent() =
        check(listOf("2026-03-01", "2026-03-02", "2026-03-03", "2026-03-09", "2026-03-10"), 2, 3)

    @Test fun duplicatesIgnored() = check(listOf("2026-03-10", "2026-03-10", "2026-03-09"), 2, 2)
    @Test fun futureDaysIgnored() = check(listOf("2026-03-11"), 0, 0)

    @Test fun leapYear() =
        check(listOf("2024-02-28", "2024-02-29", "2024-03-01"), 3, 3, today = "2024-03-01")

    @Test fun yearBoundary() = check(listOf("2025-12-31", "2026-01-01"), 2, 2, today = "2026-01-01")

    @Test fun invalidDatesThrow() {
        val invalid = listOf(
            "2026-13-01", "2026-02-30", "2025-02-29", "26-03-10", "2026/03/10", "", "2026-3-1",
            "+026-03-10", "2026-+3-10", "2026-03-+9", "٢٠٢٦-٠٣-١٠",
        )
        for (bad in invalid) {
            assertFailsWith<IllegalArgumentException>(bad) { computeStreak(listOf(bad), "2026-03-10") }
        }
    }
}
