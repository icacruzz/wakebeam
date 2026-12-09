package com.example.wakebeam

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.content.ContextCompat

class AlarmReceiver : BroadcastReceiver() {

    companion object {
        const val ACTION_TRIGGER_ALARM = "com.example.wakebeam.ACTION_TRIGGER_ALARM"
        const val ACTION_STOP_ALARM = "com.example.wakebeam.ACTION_STOP_ALARM"
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_TRIGGER_ALARM -> {
                val serviceIntent = Intent(context, AlarmForegroundService::class.java).apply {
                    action = AlarmForegroundService.ACTION_START_ALARM
                    putExtra(
                        AlarmForegroundService.EXTRA_ALARM_ID,
                        intent.getIntExtra(AlarmForegroundService.EXTRA_ALARM_ID, 0)
                    )
                    putExtra(
                        AlarmForegroundService.EXTRA_SOUND_NAME,
                        intent.getStringExtra(AlarmForegroundService.EXTRA_SOUND_NAME)
                    )
                    putExtra(
                        AlarmForegroundService.EXTRA_TITLE,
                        intent.getStringExtra(AlarmForegroundService.EXTRA_TITLE)
                    )
                    putExtra(
                        AlarmForegroundService.EXTRA_BODY,
                        intent.getStringExtra(AlarmForegroundService.EXTRA_BODY)
                    )
                }
                ContextCompat.startForegroundService(context, serviceIntent)
            }

            ACTION_STOP_ALARM -> {
                val prefs = context.getSharedPreferences(
                    AlarmForegroundService.PREFS_NAME,
                    Context.MODE_PRIVATE
                )
                prefs.edit().putBoolean(AlarmForegroundService.KEY_IS_ALARM_ACTIVE, false).apply()

                val alarmId = intent.getIntExtra(
                    AlarmForegroundService.EXTRA_ALARM_ID,
                    prefs.getInt(AlarmForegroundService.KEY_ALARM_ID, 0)
                )
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val triggerIntent = Intent(context, AlarmReceiver::class.java).apply {
                    action = ACTION_TRIGGER_ALARM
                }
                val pendingIntent = PendingIntent.getBroadcast(
                    context,
                    alarmId,
                    triggerIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                alarmManager.cancel(pendingIntent)

                val stopServiceIntent = Intent(context, AlarmForegroundService::class.java).apply {
                    action = AlarmForegroundService.ACTION_STOP_ALARM
                }
                context.stopService(stopServiceIntent)
            }
        }
    }
}
