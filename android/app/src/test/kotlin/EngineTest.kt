package io.github.cooper81.denns_erinnerung

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

class EngineTest {
    private val zone = TimeZone.getTimeZone("Europe/Berlin")
    private val engine = Engine(zone)

    private fun at(y: Int, m: Int, d: Int, h: Int, min: Int = 0) =
        Calendar.getInstance(zone).apply { clear(); set(y, m - 1, d, h, min) }.timeInMillis

    private fun rule(repeat: Int, day: Int = 20261223, done: Set<Int> = emptySet(), paused: Set<Int> = emptySet()) =
        Rule(1, "x", "", day, 8 * 60, repeat, done, paused)

    /** Meldet an jedem Zeitpunkt, ob erinnert wurde. */
    private fun run(rule: Rule, vararg minutes: Int): List<Boolean> {
        var states = engine.tick(listOf(rule), emptyMap(), at(2026, 12, 23, 7)).states
        return minutes.map {
            val result = engine.tick(listOf(rule), states, at(2026, 12, 23, 8, it))
            states = result.states
            result.show.isNotEmpty()
        }
    }

    @Test
    fun nurAnDenGewaehltenWochentagen() {
        // Der 23. Dezember 2026 ist ein Mittwoch; gewählt sind Montag und Freitag.
        val rules = listOf(rule(2).copy(weekdays = 1 or 16))
        val result = engine.tick(rules, emptyMap(), at(2026, 12, 23, 9))
        assertEquals(at(2026, 12, 25, 8), result.nextAlarm)
    }

    @Test
    fun haktNachBisZurBestaetigung() {
        assertEquals(
            listOf(true, false, true, true, true),
            run(rule(0), 0, 4, 5, 10, 15),
        )
    }

    @Test
    fun haktNachSoOftWieGewuenscht() {
        assertEquals(
            listOf(true, true, true, false, false),
            run(rule(0).copy(nagMinutes = 2, nagCount = 2), 0, 2, 4, 6, 8),
        )
        assertEquals(listOf(true, false, false), run(rule(0).copy(nagCount = 0), 0, 5, 10))
    }

    @Test
    fun bestaetigenBeendetDasNachhaken() {
        val rules = listOf(rule(0))
        val start = engine.tick(rules, emptyMap(), at(2026, 12, 23, 7))
        val due = engine.tick(rules, start.states, at(2026, 12, 23, 8))
        assertEquals(at(2026, 12, 23, 8, 5), due.nextAlarm)
        val done = engine.tick(listOf(rule(0, done = setOf(20261223))), due.states, at(2026, 12, 23, 8, 5))
        assertEquals(0, done.show.size)
        assertNull(done.states.getValue(1).open)
        assertNull(done.nextAlarm)
    }

    @Test
    fun nachSpaeterGehtEsNormalWeiter() {
        val rule = rule(0).copy(nagCount = 1)
        val start = engine.tick(listOf(rule), emptyMap(), at(2026, 12, 23, 7))
        val due = engine.tick(listOf(rule), start.states, at(2026, 12, 23, 8))
        val later = due.states.getValue(1).copy(open = Open(20261223, at(2026, 12, 23, 8, 30), -1))
        val again = engine.tick(listOf(rule), mapOf(1 to later), at(2026, 12, 23, 8, 30))
        assertEquals(1, again.show.size)
        assertEquals(at(2026, 12, 23, 8, 35), again.nextAlarm)
    }

    @Test
    fun meldetSichZurZeitUndNurEinmal() {
        val rules = listOf(rule(1).copy(nagCount = 0))
        val start = engine.tick(rules, emptyMap(), at(2026, 12, 23, 7))
        assertEquals(0, start.show.size)
        assertEquals(at(2026, 12, 23, 8), start.nextAlarm)
        val due = engine.tick(rules, start.states, at(2026, 12, 23, 8))
        assertEquals(20261223, due.show.single().second)
        assertEquals(at(2026, 12, 24, 8), due.nextAlarm)
        assertEquals(0, engine.tick(rules, due.states, at(2026, 12, 23, 8, 1)).show.size)
    }

    @Test
    fun neuesEreignisInDerVergangenheitBleibtStill() {
        val result = engine.tick(listOf(rule(0)), emptyMap(), at(2026, 12, 23, 12))
        assertEquals(0, result.show.size)
        assertNull(result.nextAlarm)
    }

    @Test
    fun spaeterErinnertErneut() {
        val rules = listOf(rule(0))
        val start = engine.tick(rules, emptyMap(), at(2026, 12, 23, 7))
        val due = engine.tick(rules, start.states, at(2026, 12, 23, 8))
        val snoozed = due.states.getValue(1).copy(open = Open(20261223, at(2026, 12, 23, 8, 30)))
        val waiting = engine.tick(rules, mapOf(1 to snoozed), at(2026, 12, 23, 8, 1))
        assertEquals(at(2026, 12, 23, 8, 30), waiting.nextAlarm)
        assertEquals(1, engine.tick(rules, waiting.states, at(2026, 12, 23, 8, 30)).show.size)
    }

    @Test
    fun bestaetigtUndPausiertZaehltNicht() {
        val start = engine.tick(listOf(rule(1)), emptyMap(), at(2026, 12, 23, 7))
        val skipped = listOf(rule(1, done = setOf(20261223), paused = setOf(20261224)))
        val result = engine.tick(skipped, start.states, at(2026, 12, 24, 9))
        assertEquals(0, result.show.size)
        assertEquals(at(2026, 12, 25, 8), result.nextAlarm)
    }

    @Test
    fun nachLangerPauseNurDerLetzteTermin() {
        val rules = listOf(rule(1).copy(nagCount = 0))
        val start = engine.tick(rules, emptyMap(), at(2026, 12, 23, 7))
        val result = engine.tick(rules, start.states, at(2027, 3, 29, 9))
        assertEquals(20270329, result.show.single().second)
        // Auch nach der Zeitumstellung um 08:00.
        assertEquals(at(2027, 3, 30, 8), result.nextAlarm)
    }

    @Test
    fun monatlichAmEinunddreissigsten() {
        val result = engine.tick(listOf(rule(3, day = 20270131)), emptyMap(), at(2027, 2, 1, 7))
        assertEquals(at(2027, 2, 28, 8), result.nextAlarm)
    }
}
