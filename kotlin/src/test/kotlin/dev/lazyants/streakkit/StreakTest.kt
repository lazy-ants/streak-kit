package dev.lazyants.streakkit

import java.util.Locale
import java.util.TimeZone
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

    @Test fun isoDayDependsOnTheTimeZone() {
        val instant = 1_773_185_400_000 // 2026-03-10T23:30:00Z
        val zones = mapOf("UTC" to "2026-03-10", "Asia/Tokyo" to "2026-03-11", "America/New_York" to "2026-03-10")
        for ((id, day) in zones) assertEquals(day, isoDay(instant, TimeZone.getTimeZone(id)), id)
    }

    @Test fun isoDayIgnoresTheDefaultLocale() {
        val before = Locale.getDefault()
        try {
            for (tag in listOf("ar-SA-u-nu-arab", "th-TH-u-ca-buddhist-nu-thai", "ja-JP-u-ca-japanese")) {
                Locale.setDefault(Locale.forLanguageTag(tag))
                assertEquals("2026-03-10", isoDay(1_773_144_000_000, TimeZone.getTimeZone("UTC")), tag)
            }
        } finally {
            Locale.setDefault(before)
        }
    }

    @Test fun isoDayPadsAndCanBeParsed() {
        val utc = TimeZone.getTimeZone("UTC")
        assertEquals("1970-01-01", isoDay(0, utc))
        assertEquals(1, parseDay(isoDay(86_400_000, utc)))
    }
}
