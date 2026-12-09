package com.example.wakebeam

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        val prefs = context.getSharedPreferences(
            AlarmForegroundService.PREFS_NAME,
            Context.MODE_PRIVATE
        )
        val isActive = prefs.getBoolean(AlarmForegroundService.KEY_IS_ALARM_ACTIVE, false)
        if (!isActive) return

        val alarmId = prefs.getInt(AlarmForegroundService.KEY_ALARM_ID, 0)
        val soundName = prefs.getString(
            AlarmForegroundService.KEY_SOUND_NAME,
            "dennish18_biohazard_alarm_143105"
        )
        val title = prefs.getString(AlarmForegroundService.KEY_TITLE, "Wakebeam Alarm")
        val body = prefs.getString(AlarmForegroundService.KEY_BODY, "Waktunya bangun!")
        var triggerAt = prefs.getLong(AlarmForegroundService.KEY_NEXT_TRIGGER, 0L)
        val now = System.currentTimeMillis()
        if (triggerAt <= now) {
            triggerAt = now + 5_000L
        }

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val alarmIntent = Intent(context, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_ALARM
            putExtra(AlarmForegroundService.EXTRA_ALARM_ID, alarmId)
            putExtra(AlarmForegroundService.EXTRA_SOUND_NAME, soundName)
            putExtra(AlarmForegroundService.EXTRA_TITLE, title)
            putExtra(AlarmForegroundService.EXTRA_BODY, body)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            alarmId,
            alarmIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
        } else {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
        }
    }
}
