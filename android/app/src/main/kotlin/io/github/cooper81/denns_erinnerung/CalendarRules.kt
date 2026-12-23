package io.github.cooper81.denns_erinnerung

import java.util.Calendar
import java.util.TimeZone

/** Ein Termin aus dem Android-Kalender. */
data class CalEvent(
    val eventId: Long,
    val calendarId: Long,
    val title: String,
    val location: String,
    val description: String,
    val begin: Long,
    val end: Long,
    val allDay: Boolean,
)

/** Eine Regel: Wenn [word] im Kalender steht, dann pausieren oder erinnern. */
data class CalRule(
    val id: Int,
    val word: String,
    /** `null`: alle Kalender. */
    val calendarId: Long? = null,
    val pause: Boolean = true,
    /** Welche Ereignisse pausieren. Leer heißt: alle. */
    val targets: Set<Int> = emptySet(),
    val name: String = "",
    val note: String = "",
    val amount: Int = 0,
    /** 0 Minuten, 1 Stunden, 2 Tage. */
    val unit: Int = 0,
    val before: Boolean = true,
    val fromEnd: Boolean = false,
    /** Nur bei Tagen: Uhrzeit in Minuten seit Mitternacht. */
    val atMinute: Int? = null,
    val nagMinutes: Int = 5,
    val nagCount: Int? = null,
)

/** An [day] pausieren die Ereignisse [targets] wegen [reason]. */
data class Pause(val day: Int, val targets: Set<Int>, val reason: String)

/** Wertet die Regeln aus. Ohne Android, damit es testbar bleibt. */
class CalendarRules(private val zone: TimeZone = TimeZone.getDefault()) {
    fun matches(rule: CalRule, event: CalEvent): Boolean {
        val word = rule.word.trim()
        if (word.isEmpty()) return false
        if (rule.calendarId != null && rule.calendarId != event.calendarId) return false
        return listOf(event.title, event.location, event.description)
            .any { it.contains(word, ignoreCase = true) }
    }

    /**
     * Beginn oder Ende als Zeit hier. Ganztägige Termine speichert Android als
     * Mitternacht in Weltzeit, gemeint ist aber Mitternacht am Ort.
     */
    private fun local(time: Long, allDay: Boolean): Calendar {
        if (!allDay) return Calendar.getInstance(zone).apply { timeInMillis = time }
        val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply { timeInMillis = time }
        return Calendar.getInstance(zone).apply {
            clear()
            set(utc.get(Calendar.YEAR), utc.get(Calendar.MONTH), utc.get(Calendar.DAY_OF_MONTH))
        }
    }

    private fun dayKey(c: Calendar) =
        c.get(Calendar.YEAR) * 10000 + (c.get(Calendar.MONTH) + 1) * 100 + c.get(Calendar.DAY_OF_MONTH)

    /** Alle Tage, die der Termin berührt. */
    fun days(event: CalEvent): List<Int> {
        val day = local(event.begin, event.allDay)
        // Das Ende zählt selbst nicht mehr dazu.
        val last = dayKey(local(maxOf(event.begin, event.end - 1), event.allDay))
        day.set(Calendar.HOUR_OF_DAY, 12)
        val days = mutableListOf<Int>()
        while (dayKey(day) <= last && days.size < 500) {
            days.add(dayKey(day))
            day.add(Calendar.DAY_OF_MONTH, 1)
        }
        return days
    }

    fun pauses(rules: List<CalRule>, events: List<CalEvent>): List<Pause> =
        rules.filter { it.pause }.flatMap { rule ->
            events.filter { matches(rule, it) }.flatMap { event ->
                days(event).map { Pause(it, rule.targets, event.title) }
            }
        }

    /** Wann eine Erinnerungs-Regel für den Termin meldet. */
    fun time(rule: CalRule, event: CalEvent): Calendar {
        val c = local(if (rule.fromEnd) event.end else event.begin, event.allDay)
        val amount = if (rule.before) -rule.amount else rule.amount
        when (rule.unit) {
            0 -> c.add(Calendar.MINUTE, amount)
            1 -> c.add(Calendar.HOUR_OF_DAY, amount)
            else -> {
                c.add(Calendar.DAY_OF_MONTH, amount)
                rule.atMinute?.let {
                    c.set(Calendar.HOUR_OF_DAY, it / 60)
                    c.set(Calendar.MINUTE, it % 60)
                }
            }
        }
        return c
    }

    /**
     * Die Erinnerungen aus dem Kalender als einmalige Ereignisse. Ihre Nummern
     * sind negativ, damit sie den eigenen Ereignissen nicht in die Quere kommen.
     */
    fun reminders(rules: List<CalRule>, events: List<CalEvent>): List<Rule> =
        rules.filter { !it.pause }.flatMap { rule ->
            events.filter { matches(rule, it) }.map { event ->
                val c = time(rule, event)
                // Bleibt gleich, solange der Termin am selben Tag beginnt.
                val key = "${rule.id}/${event.eventId}/${dayKey(local(event.begin, event.allDay))}"
                Rule(
                    id = -1 - (key.hashCode() and 0x3fffffff),
                    name = rule.name.ifBlank { event.title },
                    note = rule.note,
                    day = dayKey(c),
                    minute = c.get(Calendar.HOUR_OF_DAY) * 60 + c.get(Calendar.MINUTE),
                    repeat = 0,
                    nagMinutes = rule.nagMinutes,
                    nagCount = rule.nagCount,
                )
            }
        }.distinctBy { it.id }

    /** Die eigenen Ereignisse mit den Tagen, an denen sie aussetzen. */
    fun apply(own: List<Rule>, pauses: List<Pause>): List<Rule> = own.map { rule ->
        val days = pauses.filter { it.targets.isEmpty() || rule.id in it.targets }.map { it.day }
        rule.copy(paused = rule.paused + days)
    }
}
