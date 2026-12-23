package io.github.cooper81.denns_erinnerung

import android.Manifest
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.provider.CalendarContract
import android.util.Log

/** Liest den Android-Kalender. Geschrieben wird nie. */
object CalendarStore {
    private const val DAY = 86_400_000L
    private const val JOB = 1

    fun allowed(context: Context) =
        context.checkSelfPermission(Manifest.permission.READ_CALENDAR) ==
            PackageManager.PERMISSION_GRANTED

    fun calendars(context: Context): List<Map<String, Any>> {
        if (!allowed(context)) return emptyList()
        val columns = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.CALENDAR_DISPLAY_NAME,
            CalendarContract.Calendars.ACCOUNT_NAME,
        )
        val result = mutableListOf<Map<String, Any>>()
        context.contentResolver
            .query(CalendarContract.Calendars.CONTENT_URI, columns, null, null, columns[1])
            ?.use {
                while (it.moveToNext()) {
                    result.add(
                        mapOf(
                            "id" to it.getLong(0),
                            "name" to (it.getString(1) ?: ""),
                            "account" to (it.getString(2) ?: ""),
                        ),
                    )
                }
            }
        return result
    }

    /** Alle Termine von vor 40 Tagen bis in gut einem Jahr, Serien einzeln. */
    fun events(context: Context): List<CalEvent> {
        if (!allowed(context)) return emptyList()
        val now = System.currentTimeMillis()
        val uri = CalendarContract.Instances.CONTENT_URI.buildUpon().also {
            ContentUris.appendId(it, now - 40 * DAY)
            ContentUris.appendId(it, now + 400 * DAY)
        }.build()
        val columns = arrayOf(
            CalendarContract.Instances.EVENT_ID,
            CalendarContract.Instances.CALENDAR_ID,
            CalendarContract.Instances.TITLE,
            CalendarContract.Instances.EVENT_LOCATION,
            CalendarContract.Instances.DESCRIPTION,
            CalendarContract.Instances.BEGIN,
            CalendarContract.Instances.END,
            CalendarContract.Instances.ALL_DAY,
        )
        val result = mutableListOf<CalEvent>()
        try {
            context.contentResolver.query(uri, columns, null, null, CalendarContract.Instances.BEGIN)
                ?.use {
                    while (it.moveToNext()) {
                        result.add(
                            CalEvent(
                                it.getLong(0), it.getLong(1), it.getString(2) ?: "",
                                it.getString(3) ?: "", it.getString(4) ?: "",
                                it.getLong(5), it.getLong(6), it.getInt(7) == 1,
                            ),
                        )
                    }
                }
        } catch (error: Exception) {
            Log.w("Erinnerung", "Kalender nicht lesbar", error)
        }
        return result
    }

    /** Lässt Android Bescheid geben, sobald sich im Kalender etwas ändert. */
    fun watch(context: Context, wanted: Boolean) {
        val scheduler = context.getSystemService(JobScheduler::class.java)
        if (!wanted || !allowed(context)) {
            scheduler.cancel(JOB)
            return
        }
        if (scheduler.getPendingJob(JOB) != null) return
        scheduler.schedule(
            JobInfo.Builder(JOB, ComponentName(context, CalendarJob::class.java))
                .addTriggerContentUri(
                    JobInfo.TriggerContentUri(
                        CalendarContract.CONTENT_URI,
                        JobInfo.TriggerContentUri.FLAG_NOTIFY_FOR_DESCENDANTS,
                    ),
                )
                .setTriggerContentUpdateDelay(2_000)
                .setTriggerContentMaxDelay(30_000)
                .build(),
        )
    }
}

/** Läuft nach Änderungen im Kalender, auch bei geschlossener App. */
class CalendarJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        val context = applicationContext
        // Erst wenn dieser Auftrag beendet ist, lässt sich der nächste stellen.
        Handler(Looper.getMainLooper()).post { Reminders.run(context) }
        return false
    }

    override fun onStopJob(params: JobParameters) = false
}
