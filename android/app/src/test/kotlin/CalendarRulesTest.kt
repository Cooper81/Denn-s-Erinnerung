package io.github.cooper81.denns_erinnerung

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

class CalendarRulesTest {
    private val zone = TimeZone.getTimeZone("Europe/Berlin")
    private val logic = CalendarRules(zone)
    private val engine = Engine(zone)

    private fun at(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0, utc: Boolean = false) =
        Calendar.getInstance(if (utc) TimeZone.getTimeZone("UTC") else zone).apply {
            clear()
            set(year, month - 1, day, hour, minute)
        }.timeInMillis

    /** Urlaub vom 24. bis 26., ganztägig, das Ende zählt nicht mit. */
    private val holiday = CalEvent(
        1, 7, "Urlaub Ostsee", "", "",
        at(2026, 12, 24, utc = true), at(2026, 12, 27, utc = true), true,
    )
    private val pause = CalRule(id = 1, word = "urlaub")

    private fun own(id: Int) = Rule(id, "Tabletten", "", 20261220, 8 * 60, 1, nagCount = 0)

    @Test
    fun findetDasWortUndDenKalender() {
        assertEquals(true, logic.matches(pause, holiday))
        assertEquals(true, logic.matches(pause.copy(calendarId = 7), holiday))
        assertEquals(false, logic.matches(pause.copy(calendarId = 8), holiday))
        assertEquals(false, logic.matches(pause.copy(word = " "), holiday))
        assertEquals(true, logic.matches(pause.copy(word = "müll"), holiday.copy(description = "Müll")))
    }

    @Test
    fun ganztaegigGiltFuerAlleTageDesTermins() {
        assertEquals(listOf(20261224, 20261225, 20261226), logic.days(holiday))
    }

    @Test
    fun terminUeberMitternachtBeruehrtZweiTage() {
        val night = holiday.copy(begin = at(2026, 12, 24, 22), end = at(2026, 12, 25, 2), allDay = false)
        assertEquals(listOf(20261224, 20261225), logic.days(night))
    }

    @Test
    fun pausiertAlleOderNurAusgewaehlte() {
        val all = logic.apply(listOf(own(1), own(2)), logic.pauses(listOf(pause), listOf(holiday)))
        assertEquals(listOf(3, 3), all.map { it.paused.size })
        val one = logic.apply(
            listOf(own(1), own(2)),
            logic.pauses(listOf(pause.copy(targets = setOf(2))), listOf(holiday)),
        )
        assertEquals(listOf(0, 3), one.map { it.paused.size })
    }

    @Test
    fun imUrlaubKommtNichtsUndDanachWieder() {
        val rules = logic.apply(listOf(own(1)), logic.pauses(listOf(pause), listOf(holiday)))
        var states = engine.tick(rules, emptyMap(), at(2026, 12, 23, 12)).states
        val before = engine.tick(rules, states, at(2026, 12, 23, 13))
        // Der nächste Alarm liegt hinter dem Urlaub.
        assertEquals(at(2026, 12, 27, 8), before.nextAlarm)
        states = before.states
        assertEquals(0, engine.tick(rules, states, at(2026, 12, 25, 8)).show.size)
        assertEquals(1, engine.tick(rules, states, at(2026, 12, 27, 8)).show.size)
    }

    @Test
    fun imUrlaubRuhtAuchOffenesVonGestern() {
        val daily = own(1).copy(nagCount = null)
        val start = engine.tick(listOf(daily), emptyMap(), at(2026, 12, 23, 7))
        val due = engine.tick(listOf(daily), start.states, at(2026, 12, 23, 8))
        val rules = logic.apply(listOf(daily), logic.pauses(listOf(pause), listOf(holiday)))
        val paused = engine.tick(rules, due.states, at(2026, 12, 24, 0, 1))
        assertEquals(0, paused.show.size)
        assertNull(paused.states.getValue(1).open)
    }

    @Test
    fun erinnertAmVorabend() {
        val bin = CalRule(
            id = 2, word = "Müll", pause = false, name = "Tonne rausstellen",
            amount = 1, unit = 2, atMinute = 19 * 60,
        )
        val waste = holiday.copy(title = "Müll", end = at(2026, 12, 25, utc = true))
        val rule = logic.reminders(listOf(bin), listOf(waste)).single()
        assertEquals("Tonne rausstellen", rule.name)
        assertEquals(20261223, rule.day)
        assertEquals(19 * 60, rule.minute)
        assertEquals(true, rule.id < 0)
        val start = engine.tick(listOf(rule), emptyMap(), at(2026, 12, 23, 12))
        assertEquals(1, engine.tick(listOf(rule), start.states, at(2026, 12, 23, 19)).show.size)
    }

    @Test
    fun erinnertMinutenVorBeginnOderNachEnde() {
        val meeting = holiday.copy(begin = at(2026, 12, 24, 10), end = at(2026, 12, 24, 11), allDay = false)
        val before = CalRule(id = 3, word = "Urlaub", pause = false, amount = 30)
        assertEquals(at(2026, 12, 24, 9, 30), logic.time(before, meeting).timeInMillis)
        val after = before.copy(before = false, fromEnd = true, amount = 2, unit = 1)
        assertEquals(at(2026, 12, 24, 13), logic.time(after, meeting).timeInMillis)
        // Ohne eigenen Namen heißt die Erinnerung wie der Termin.
        assertEquals("Urlaub Ostsee", logic.reminders(listOf(before), listOf(meeting)).single().name)
    }
}
