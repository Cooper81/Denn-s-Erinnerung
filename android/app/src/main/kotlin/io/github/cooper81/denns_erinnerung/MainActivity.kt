package io.github.cooper81.denns_erinnerung

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "denns/reminders")
        this.channel = channel
        Reminders.onConfirmed = { channel.invokeMethod("confirmed", null) }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "sync" -> {
                    Reminders.sync(this, call.arguments as String)
                    result.success(null)
                }
                "drain" -> result.success(Reminders.drain(this))
                "status" -> result.success(status())
                "version" -> result.success(
                    packageManager.getPackageInfo(packageName, 0).versionName,
                )
                "chooseSound" -> {
                    chooseSound()
                    result.success(null)
                }
                "calendars" -> result.success(CalendarStore.calendars(this))
                "pauses" -> result.success(Reminders.pauses(this))
                "preview" -> result.success(preview(call.arguments as String))
                "request" -> {
                    request(call.arguments as String)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        Reminders.onConfirmed = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Die nächsten Termine, die zu einer Regel passen. */
    private fun preview(json: String): List<Map<String, Any>> {
        val rule = Reminders.calendarRule(JSONObject(json))
        val logic = CalendarRules()
        val now = System.currentTimeMillis()
        return CalendarStore.events(this)
            .filter { it.end > now && logic.matches(rule, it) }
            .take(8)
            .map {
                val days = logic.days(it)
                mapOf(
                    "title" to it.title,
                    "first" to days.first(),
                    "last" to days.last(),
                    "begin" to it.begin,
                    "allDay" to it.allDay,
                )
            }
    }

    private fun status() = mapOf(
        "notifications" to getSystemService(NotificationManager::class.java)
            .areNotificationsEnabled(),
        "exactAlarms" to (Build.VERSION.SDK_INT < 31 ||
            getSystemService(AlarmManager::class.java).canScheduleExactAlarms()),
        "battery" to getSystemService(PowerManager::class.java)
            .isIgnoringBatteryOptimizations(packageName),
        "calendar" to CalendarStore.allowed(this),
    )

    private fun chooseSound() {
        val intent = if (Build.VERSION.SDK_INT >= 26) {
            Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_CHANNEL_ID, Reminders.channel(this))
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
        }
        startActivity(intent.putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
    }

    private fun askCalendar() {
        val prefs = getSharedPreferences("reminders", MODE_PRIVATE)
        val permission = Manifest.permission.READ_CALENDAR
        if (!prefs.getBoolean("askedCalendar", false) ||
            shouldShowRequestPermissionRationale(permission)
        ) {
            prefs.edit().putBoolean("askedCalendar", true).apply()
            requestPermissions(arrayOf(permission), 2)
        } else {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName"),
                ),
            )
        }
    }

    private fun request(what: String) {
        val own = Uri.parse("package:$packageName")
        when (what) {
            "notifications" -> {
                val prefs = getSharedPreferences("reminders", MODE_PRIVATE)
                val permission = Manifest.permission.POST_NOTIFICATIONS
                val canAsk = Build.VERSION.SDK_INT >= 33 &&
                    checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED &&
                    (!prefs.getBoolean("asked", false) ||
                        shouldShowRequestPermissionRationale(permission))
                if (canAsk) {
                    prefs.edit().putBoolean("asked", true).apply()
                    requestPermissions(arrayOf(permission), 1)
                } else if (Build.VERSION.SDK_INT >= 26) {
                    // Android fragt nicht noch einmal, also in die Einstellungen.
                    startActivity(
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                    )
                }
            }
            "exactAlarms" -> if (Build.VERSION.SDK_INT >= 31) {
                startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, own))
            }
            "calendar" -> askCalendar()
            "battery" -> startActivity(
                Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, own),
            )
        }
    }
}
