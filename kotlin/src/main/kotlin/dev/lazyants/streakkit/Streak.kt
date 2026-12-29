package dev.lazyants.streakkit

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.Locale
import java.util.TimeZone

/** [atRisk]: the current streak is alive, but `today` is not completed yet. */
data class StreakResult(val current: Int, val longest: Int, val atRisk: Boolean = false)

/**
 * Computes the current and longest streak from ISO (`YYYY-MM-DD`) dates.
 * See SPEC.md at the repository root. Pure Kotlin so it runs on Android and the JVM.
 *
 * @throws IllegalArgumentException for invalid dates.
 */
fun computeStreak(completions: Iterable<String>, today: String): StreakResult {
    val todayNumber = parseDay(today)
    val days = HashSet<Long>()
    for (text in completions) {
        val n = parseDay(text)
        if (n <= todayNumber) days.add(n)
    }
    val run = current(days, todayNumber)
    return StreakResult(current = run, longest = longest(days), atRisk = run > 0 && todayNumber !in days)
}

/**
 * The `YYYY-MM-DD` day of [epochMillis] on a wall clock in [timeZone].
 *
 * Always uses the Gregorian calendar and ASCII digits, whatever the default locale is, and works on
 * every Android version without desugaring.
 */
fun isoDay(epochMillis: Long, timeZone: TimeZone = TimeZone.getDefault()): String {
    val c = GregorianCalendar(timeZone, Locale.ROOT).apply { timeInMillis = epochMillis }
    return "%04d-%02d-%02d".format(
        Locale.ROOT, c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH),
    )
}

private fun current(days: Set<Long>, today: Long): Int {
    var cursor = if (today in days) today else today - 1
    var count = 0
    while (cursor in days) {
        count++
        cursor--
    }
    return count
}

private fun longest(days: Set<Long>): Int {
    var best = 0
    for (start in days) {
        if ((start - 1) in days) continue
        var length = 1
        while ((start + length) in days) length++
        if (length > best) best = length
    }
    return best
}

// Not \d: on Android it matches digits of every script.
private val ISO_DATE = Regex("""^([0-9]{4})-([0-9]{2})-([0-9]{2})$""")

/** Parses `YYYY-MM-DD` into days since 1970-01-01, independent of the time zone. */
internal fun parseDay(text: String): Long {
    val m = ISO_DATE.matchEntire(text) ?: throw IllegalArgumentException("Invalid date: '$text'")
    val (y, mo, d) = m.destructured.toList().map { it.toInt() }
    require(mo in 1..12 && d in 1..daysIn(mo, y)) { "Invalid date: '$text'" }
    return daysFromCivil(y, mo, d)
}

private fun isLeap(y: Int) = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

private fun daysIn(month: Int, year: Int) = when (month) {
    2 -> if (isLeap(year)) 29 else 28
    4, 6, 9, 11 -> 30
    else -> 31
}

// Howard Hinnant's days_from_civil.
private fun daysFromCivil(year: Int, month: Int, day: Int): Long {
    val y = if (month <= 2) year - 1 else year
    val era = (if (y >= 0) y else y - 399) / 400
    val yoe = y - era * 400
    val mp = (month + 9) % 12
    val doy = (153 * mp + 2) / 5 + day - 1
    val doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era.toLong() * 146097 + doe - 719468
}
