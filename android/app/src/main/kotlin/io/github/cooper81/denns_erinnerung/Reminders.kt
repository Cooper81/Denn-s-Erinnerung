package io.github.cooper81.denns_erinnerung

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Stellt die Alarme und zeigt die Benachrichtigungen. Läuft ohne die
 * Oberfläche, also auch bei geschlossener App.
 */
object Reminders {
    private const val CHANNEL = "reminders"
    const val ALARM = "alarm"
    const val CONFIRM = "confirm"
    const val SNOOZE = "snooze"

    /** Meldet der offenen App, dass es Neues abzuholen gibt. */
    var onConfirmed: (() -> Unit)? = null

    private fun prefs(context: Context) =
        context.getSharedPreferences("reminders", Context.MODE_PRIVATE)

    private fun plan(context: Context) = JSONObject(prefs(context).getString("plan", "{}")!!)

    fun sync(context: Context, plan: String) {
        prefs(context).edit().putString("plan", plan).commit()
        run(context)
    }

    private fun ints(array: JSONArray?) =
        (0 until (array?.length() ?: 0)).map { array!!.getInt(it) }.toSet()

    fun calendarRule(r: JSONObject) = CalRule(
        id = r.optInt("id"),
        word = r.optString("word"),
        calendarId = if (r.has("calendarId")) r.getLong("calendarId") else null,
        pause = r.optBoolean("pause", true),
        targets = ints(r.optJSONArray("targets")),
        name = r.optString("name"),
        note = r.optString("note"),
        amount = r.optInt("amount"),
        unit = r.optInt("unit"),
        before = r.optBoolean("before", true),
        fromEnd = r.optBoolean("fromEnd"),
        atMinute = if (r.has("atMinute")) r.getInt("atMinute") else null,
        nagMinutes = r.optInt("nagMinutes", 5),
        nagCount = if (r.has("nagCount")) r.getInt("nagCount") else null,
    )

    private fun calendarRules(context: Context): List<CalRule> {
        val rules = plan(context).optJSONArray("calendar") ?: return emptyList()
        return (0 until rules.length()).map { calendarRule(rules.getJSONObject(it)) }
    }

    /** Die Tage, an denen der Kalender pausiert, für die Listen der App. */
    fun pauses(context: Context): List<Map<String, Any>> {
        val rules = calendarRules(context)
        if (rules.none { it.pause }) return emptyList()
        return CalendarRules().pauses(rules, CalendarStore.events(context)).map {
            mapOf("day" to it.day, "targets" to it.targets.toList(), "reason" to it.reason)
        }
    }

    /** Eigene Ereignisse samt Pausen, dazu die Erinnerungen aus dem Kalender. */
    private fun rules(context: Context): List<Rule> {
        val own = ownRules(context)
        val rules = calendarRules(context)
        if (rules.isEmpty()) return own
        val logic = CalendarRules()
        val events = CalendarStore.events(context)
        val queued = confirmed(context)
        val fromCalendar = logic.reminders(rules, events).map { rule ->
            rule.copy(done = queued.filter { it.first == rule.id }.map { it.second }.toSet())
        }
        return logic.apply(own, logic.pauses(rules, events)) + fromCalendar
    }

    private fun ownRules(context: Context): List<Rule> {
        val events = plan(context).optJSONArray("events") ?: return emptyList()
        // Bestätigt, aber noch nicht von der App abgeholt, zählt auch.
        val queued = confirmed(context)
        return (0 until events.length()).map { i ->
            val e = events.getJSONObject(i)
            val id = e.getInt("id")
            Rule(
                id, e.getString("name"), e.optString("note"),
                e.getInt("day"), e.getInt("minute"), e.getInt("repeat"),
                ints(e.optJSONArray("done")) + queued.filter { it.first == id }.map { it.second },
                ints(e.optJSONArray("paused")),
                e.optInt("nagMinutes", 5),
                if (e.has("nagCount")) e.getInt("nagCount") else null,
                e.optInt("weekdays", 0),
            )
        }
    }

    private fun states(context: Context): Map<Int, State> {
        val json = JSONObject(prefs(context).getString("state", "{}")!!)
        return json.keys().asSequence().associate { key ->
            val s = json.getJSONObject(key)
            val open = if (s.has("day")) {
                Open(
                    s.getInt("day"),
                    if (s.has("remindAt")) s.getLong("remindAt") else null,
                    s.optInt("sent"),
                )
            } else {
                null
            }
            key.toInt() to State(s.getString("signature"), s.getLong("after"), open)
        }
    }

    private fun save(context: Context, states: Map<Int, State>) {
        val json = JSONObject()
        for ((id, state) in states) {
            val s = JSONObject().put("signature", state.signature).put("after", state.after)
            state.open?.let { s.put("day", it.day).put("sent", it.sent) }
            state.open?.remindAt?.let { s.put("remindAt", it) }
            json.put(id.toString(), s)
        }
        prefs(context).edit().putString("state", json.toString()).commit()
    }

    private fun confirmed(context: Context): List<Triple<Int, Int, Long>> {
        val array = JSONArray(prefs(context).getString("confirmed", "[]")!!)
        return (0 until array.length()).map {
            val c = array.getJSONArray(it)
            Triple(c.getInt(0), c.getInt(1), c.getLong(2))
        }
    }

    /** Gibt die Bestätigungen aus den Benachrichtigungen ab und leert sie. */
    fun drain(context: Context): List<Map<String, Any>> {
        val result = confirmed(context).map {
            mapOf("eventId" to it.first, "day" to it.second, "at" to it.third)
        }
        prefs(context).edit().remove("confirmed").commit()
        return result
    }

    /**
     * Prüft, was fällig ist, und stellt den nächsten Wecker. Nach einem
     * Neustart zeigt [reshow] die offenen Erinnerungen wieder an.
     */
    fun run(context: Context, reshow: Boolean = false) {
        val before = states(context)
        val rules = rules(context)
        val result = Engine().tick(rules, before, System.currentTimeMillis())
        val manager = context.getSystemService(NotificationManager::class.java)
        for ((id, state) in before) {
            if (state.open != null && result.states[id]?.open == null) manager.cancel(id)
        }
        val show = result.show.toMutableList()
        if (reshow) {
            for (rule in rules) {
                val open = result.states[rule.id]?.open ?: continue
                // Verschobene warten auf ihre Zeit.
                if (open.sent >= 0 && show.none { it.first.id == rule.id }) {
                    show.add(rule to open.day)
                }
            }
        }
        save(context, result.states)
        for ((rule, day) in show) notify(context, rule, day)
        // Mit Kalender-Regeln spätestens nach sechs Stunden neu nachsehen.
        val fromCalendar = calendarRules(context).isNotEmpty()
        val refresh = if (fromCalendar) System.currentTimeMillis() + 6 * 3_600_000L else null
        schedule(context, listOfNotNull(result.nextAlarm, refresh).minOrNull())
        CalendarStore.watch(context, fromCalendar)
    }

    fun confirm(context: Context, id: Int, day: Int) {
        val array = JSONArray(prefs(context).getString("confirmed", "[]")!!)
        array.put(JSONArray().put(id).put(day).put(System.currentTimeMillis()))
        prefs(context).edit().putString("confirmed", array.toString()).commit()
        context.getSystemService(NotificationManager::class.java).cancel(id)
        run(context)
        onConfirmed?.invoke()
    }

    fun snooze(context: Context, id: Int, day: Int, minutes: Int) {
        context.getSystemService(NotificationManager::class.java).cancel(id)
        val states = states(context).toMutableMap()
        val state = states[id] ?: return
        states[id] = state.copy(
            open = Open(day, System.currentTimeMillis() + minutes * 60_000L, sent = -1),
        )
        save(context, states)
        run(context)
    }

    private fun schedule(context: Context, time: Long?) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val intent = broadcast(context, ALARM, 0, 0, 0)
        if (time == null) {
            alarms.cancel(intent)
            return
        }
        // Bewusst kein setAlarmClock: Das zeigte oben dauerhaft ein
        // Weckersymbol. Im Ruhezustand bremst Android diese Alarme auf einen
        // alle neun Minuten, außer die App ist von der Akku-Optimierung
        // ausgenommen. Darum fragt die Startseite danach.
        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent)
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent)
        }
    }

    private fun open(context: Context): PendingIntent = PendingIntent.getActivity(
        context, 0, Intent(context, MainActivity::class.java),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun broadcast(context: Context, action: String, id: Int, day: Int, minutes: Int) =
        PendingIntent.getBroadcast(
            context, 0,
            Intent(context, ReminderReceiver::class.java)
                .setAction(action)
                // Unterscheidet die Knöpfe der Ereignisse voneinander.
                .setData(Uri.parse("reminder://$id/$action/$minutes"))
                .putExtra("id", id).putExtra("day", day).putExtra("minutes", minutes),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    /**
     * Ton und Vibration eines Kanals lässt Android nicht mehr ändern. Darum
     * gibt es für jede Wahl einen eigenen.
     */
    fun channel(context: Context): String {
        val texts = plan(context).optJSONObject("texts") ?: JSONObject()
        val sound = texts.optBoolean("sound", true)
        val vibrate = texts.optBoolean("vibrate", true)
        val id = CHANNEL + (if (sound) "" else "_mute") + (if (vibrate) "" else "_still")
        if (Build.VERSION.SDK_INT >= 26) {
            val manager = context.getSystemService(NotificationManager::class.java)
            for (other in listOf("", "_mute", "_still", "_mute_still")) {
                if (CHANNEL + other != id) manager.deleteNotificationChannel(CHANNEL + other)
            }
            manager.createNotificationChannel(
                NotificationChannel(
                    id, texts.optString("channel", "Erinnerungen"),
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    if (!sound) setSound(null, null)
                    enableVibration(vibrate)
                    lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                },
            )
        }
        return id
    }

    private fun notify(context: Context, rule: Rule, day: Int) {
        val manager = context.getSystemService(NotificationManager::class.java)
        val texts = plan(context).optJSONObject("texts") ?: JSONObject()
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(context, channel(context))
        } else {
            var defaults = Notification.DEFAULT_LIGHTS
            if (texts.optBoolean("sound", true)) defaults = defaults or Notification.DEFAULT_SOUND
            if (texts.optBoolean("vibrate", true)) defaults = defaults or Notification.DEFAULT_VIBRATE
            @Suppress("DEPRECATION")
            Notification.Builder(context)
                .setPriority(Notification.PRIORITY_HIGH)
                .setDefaults(defaults)
        }
        val pattern = if (texts.optBoolean("use24h", true)) "HH:mm" else "h:mm a"
        val clock = Date(0, 0, 1, rule.minute / 60, rule.minute % 60)
        val title = texts.optString("title", "Aktivität um {0} ⏰")
            .replace("{0}", SimpleDateFormat(pattern, Locale.US).format(clock))

        // Eigene Gestaltung, damit die Knöpfe wie in der App aussehen. Die
        // Knöpfe von Android selbst lassen sich nicht gestalten.
        val text = if (rule.note.isEmpty()) rule.name else "${rule.name}\n${rule.note}"
        fun views(layout: Int, body: String) = RemoteViews(context.packageName, layout).apply {
            setTextViewText(R.id.title, title)
            setTextViewText(R.id.name, body)
        }

        fun buttons(body: String) = views(R.layout.notification_big, body).apply {
            fun button(view: Int, label: String, action: String, minutes: Int) {
                // Beide „später“-Knöpfe brechen gleich um.
                setTextViewText(view, label.replace(". ", ".\n"))
                setOnClickPendingIntent(view, broadcast(context, action, rule.id, day, minutes))
            }
            button(R.id.confirm, texts.optString("confirm", "Bestätigen"), CONFIRM, 0)
            button(R.id.later, texts.optString("later", "30 Min. später"), SNOOZE, 30)
            button(R.id.five, texts.optString("five", "5 Min. später"), SNOOZE, 5)
        }

        builder
            .setSmallIcon(R.drawable.ic_stat_reminder)
            .setLargeIcon(BitmapFactory.decodeResource(context.resources, R.mipmap.ic_launcher))
            .setColor(0xFF22D3EE.toInt())
            // Titel und Text auch ohne eigene Gestaltung, etwa für eine Uhr.
            .setContentTitle(title)
            .setContentText(text.replace('\n', ' '))
            .setStyle(Notification.DecoratedCustomViewStyle())
            // Ohne „jetzt“ neben dem App-Namen, die Uhrzeit steht im Titel.
            .setShowWhen(false)
            .setCustomContentView(views(R.layout.notification_small, rule.name))
            .setCustomBigContentView(buttons(text))
            .setCustomHeadsUpContentView(buttons(rule.name))
            .setContentIntent(open(context))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setAutoCancel(false)
            // Eine Uhr zeigt die eigene Gestaltung nicht und bekommt darum
            // dieselben drei Knöpfe als gewöhnliche Aktionen. Auf dem Handy
            // erscheinen diese nicht zusätzlich.
            .extend(
                Notification.WearableExtender().apply {
                    fun action(label: String, action: String, minutes: Int) = addAction(
                        Notification.Action.Builder(
                            Icon.createWithResource(context, R.drawable.ic_stat_reminder),
                            label,
                            broadcast(context, action, rule.id, day, minutes),
                        ).build(),
                    )
                    action(texts.optString("confirm", "Bestätigen"), CONFIRM, 0)
                    action(texts.optString("later", "30 Min. später"), SNOOZE, 30)
                    action(texts.optString("five", "5 Min. später"), SNOOZE, 5)
                },
            )
        // Vorher entfernen, damit sich eine wiederholte Meldung erneut hören lässt.
        manager.cancel(rule.id)
        manager.notify(rule.id, builder.build())
    }
}

/** Wecker und Knöpfe der Benachrichtigung. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", 0)
        val day = intent.getIntExtra("day", 0)
        when (intent.action) {
            Reminders.ALARM -> Reminders.run(context)
            Reminders.CONFIRM -> Reminders.confirm(context, id, day)
            Reminders.SNOOZE ->
                Reminders.snooze(context, id, day, intent.getIntExtra("minutes", 5))
        }
    }
}

/** Alarme gehen bei Neustart, Update und Zeitumstellung verloren oder verrutschen. */
class SystemReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED ->
                Reminders.run(context, reshow = true)
            Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> Reminders.run(context)
        }
    }
}
