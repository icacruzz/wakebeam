package com.example.wakebeam

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.wakebeam/alarm"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleAlarm" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val triggerAtMillis = call.argument<Long>("triggerAtMillis")
                            ?: System.currentTimeMillis()
                        val soundName = call.argument<String>("soundName")
                            ?: "dennish18_biohazard_alarm_143105"
                        val title = call.argument<String>("title") ?: "Wakebeam Alarm"
                        val body = call.argument<String>("body") ?: "Waktunya bangun!"

                        scheduleExactAlarm(id, triggerAtMillis, soundName, title, body)
                        result.success(true)
                    }

                    "stopAlarm" -> {
                        stopActiveAlarm()
                        result.success(true)
                    }

                    "cancelAlarm" -> {
                        val id = call.argument<Int>("id") ?: 0
                        cancelScheduledAlarm(id)
                        result.success(true)
                    }

                    "isAlarmActive" -> {
                        val prefs = getSharedPreferences(
                            AlarmForegroundService.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        result.success(
                            prefs.getBoolean(AlarmForegroundService.KEY_IS_ALARM_ACTIVE, false)
                        )
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun scheduleExactAlarm(
        id: Int,
        triggerAtMillis: Long,
        soundName: String,
        title: String,
        body: String
    ) {
        val prefs = getSharedPreferences(AlarmForegroundService.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putInt(AlarmForegroundService.KEY_ALARM_ID, id)
            .putString(AlarmForegroundService.KEY_SOUND_NAME, soundName)
            .putString(AlarmForegroundService.KEY_TITLE, title)
            .putString(AlarmForegroundService.KEY_BODY, body)
            .putLong(AlarmForegroundService.KEY_NEXT_TRIGGER, triggerAtMillis)
            .apply()

        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_ALARM
            putExtra(AlarmForegroundService.EXTRA_ALARM_ID, id)
            putExtra(AlarmForegroundService.EXTRA_SOUND_NAME, soundName)
            putExtra(AlarmForegroundService.EXTRA_TITLE, title)
            putExtra(AlarmForegroundService.EXTRA_BODY, body)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        } else {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        }
    }

    private fun cancelScheduledAlarm(id: Int) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_ALARM
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)
    }

    private fun stopActiveAlarm() {
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_STOP_ALARM
        }
        sendBroadcast(intent)
    }
}
