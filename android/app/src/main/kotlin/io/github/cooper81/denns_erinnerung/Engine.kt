package io.github.cooper81.denns_erinnerung

import java.util.Calendar
import java.util.TimeZone

/** Ein Ereignis, wie es die App übergibt. Tage sind Zahlen wie 20261223. */
data class Rule(
    val id: Int,
    val name: String,
    val note: String,
    val day: Int,
    val minute: Int,
    /** 0 einmalig, 1 täglich, 2 wöchentlich, 3 monatlich (wie in Dart). */
    val repeat: Int,
    val done: Set<Int> = emptySet(),
    val paused: Set<Int> = emptySet(),
    /** Erneutes Erinnern: Abstand in Minuten. */
    val nagMinutes: Int = 5,
    /** Wie oft. `null` heißt: bis zur Bestätigung, 0 heißt: aus. */
    val nagCount: Int? = null,
    /** Bei wöchentlich: Bit 0 Montag bis Bit 6 Sonntag, 0 heißt Tag von [day]. */
    val weekdays: Int = 0,
) {
    // Ohne Wochentage wie bisher, damit Offenes ein Update übersteht.
    val signature get() = "$day/$minute/$repeat" + if (weekdays == 0) "" else "/$weekdays"

    fun skips(day: Int) = day in done || day in paused
}

/**
 * Ein ausgelöster, noch nicht bestätigter Termin. [sent] zählt die
 * Wiederholungen, -1 heißt: auf „später“ verschoben.
 */
data class Open(val day: Int, val remindAt: Long? = null, val sent: Int = 0)

/** Was schon passiert ist: alles bis [after] ist abgearbeitet. */
data class State(val signature: String, val after: Long, val open: Open? = null)

data class Result(
    val states: Map<Int, State>,
    /** Ereignisse, deren Benachrichtigung jetzt erscheinen soll. */
    val show: List<Pair<Rule, Int>>,
    val nextAlarm: Long?,
)

/** Rechnet, wann was fällig ist. Ohne Android, damit es testbar bleibt. */
class Engine(private val zone: TimeZone = TimeZone.getDefault()) {
    private fun calendar(day: Int, minute: Int) = Calendar.getInstance(zone).apply {
        clear()
        set(day / 10000, day / 100 % 100 - 1, day % 100, minute / 60, minute % 60)
    }

    private fun dayOf(time: Long): Calendar {
        val c = Calendar.getInstance(zone).apply { timeInMillis = time }
        return calendar(dayKey(c), 12 * 60)
    }

    private fun dayKey(c: Calendar) =
        c.get(Calendar.YEAR) * 10000 + (c.get(Calendar.MONTH) + 1) * 100 + c.get(Calendar.DAY_OF_MONTH)

    /** Ob am Tag [c] ein Termin liegt, wie occurrenceOn in Dart. */
    private fun matches(rule: Rule, c: Calendar): Boolean {
        val day = dayKey(c)
        if (day < rule.day) return false
        val first = calendar(rule.day, 12 * 60)
        return when (rule.repeat) {
            0 -> day == rule.day
            1 -> true
            2 -> if (rule.weekdays == 0) {
                c.get(Calendar.DAY_OF_WEEK) == first.get(Calendar.DAY_OF_WEEK)
            } else {
                // Calendar zählt ab Sonntag = 1.
                rule.weekdays and (1 shl (c.get(Calendar.DAY_OF_WEEK) + 5) % 7) != 0
            }
            else -> c.get(Calendar.DAY_OF_MONTH) ==
                minOf(rule.day % 100, c.getActualMaximum(Calendar.DAY_OF_MONTH))
        }
    }

    /** Die Tage der Termine zwischen [from] und [until], beide in Millisekunden. */
    private fun occurrences(rule: Rule, from: Long, days: Int): Sequence<Pair<Int, Long>> {
        val start = if (rule.repeat == 0) calendar(rule.day, 12 * 60) else dayOf(from)
        return generateSequence(0) { it + 1 }
            .take(if (rule.repeat == 0) 1 else days)
            .map { (start.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, it) } }
            .filter { matches(rule, it) }
            .map { dayKey(it) to calendar(dayKey(it), rule.minute).timeInMillis }
    }

    /** Wann nach [sent] Wiederholungen die nächste kommt, sonst `null`. */
    private fun nextNag(rule: Rule, sent: Int, now: Long): Long? {
        val limit = rule.nagCount
        if (limit != null && sent >= limit) return null
        return now + maxOf(1, rule.nagMinutes) * 60_000L
    }

    fun tick(rules: List<Rule>, states: Map<Int, State>, now: Long): Result {
        val next = mutableMapOf<Int, State>()
        val show = mutableListOf<Pair<Rule, Int>>()
        val alarms = mutableListOf<Long>()
        for (rule in rules) {
            val old = states[rule.id]?.takeIf { it.signature == rule.signature }
            // Neu oder verschoben: Vergangenes meldet sich nicht mehr.
            val after = old?.after ?: (now - 60_000)
            // Pausiert heute, dann ruht auch Offenes von früher.
            val pausedToday = dayKey(dayOf(now)) in rule.paused
            var open = old?.open?.takeIf { !pausedToday && !rule.skips(it.day) }
            // Von mehreren verpassten Terminen zählt nur der letzte.
            val from = maxOf(after, now - 40L * 86_400_000)
            val due = occurrences(rule, from, 42)
                .lastOrNull { (day, time) -> time > after && time <= now && !rule.skips(day) }
            // Das Nachhaken wurde inzwischen ausgeschaltet.
            if (rule.nagCount == 0 && open != null && open.sent >= 0) {
                open = open.copy(remindAt = null)
            }
            val remindAt = open?.remindAt
            if (due != null) {
                open = Open(due.first, nextNag(rule, 0, now))
                show.add(rule to due.first)
            } else if (open != null && remindAt != null && remindAt <= now) {
                // Nach „später“ beginnt das Zählen von vorn.
                val sent = open.sent + 1
                open = Open(open.day, nextNag(rule, sent, now), sent)
                show.add(rule to open.day)
            }
            val handled = maxOf(after, now)
            next[rule.id] = State(rule.signature, handled, open)
            occurrences(rule, handled, 400)
                .firstOrNull { (day, time) -> time > handled && !rule.skips(day) }
                ?.let { alarms.add(it.second) }
            open?.remindAt?.let { alarms.add(it) }
        }
        return Result(next, show, alarms.minOrNull())
    }
}
