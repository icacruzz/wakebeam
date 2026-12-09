package com.example.wakebeam

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.NotificationCompat

class AlarmForegroundService : Service() {

    companion object {
        const val CHANNEL_ID = "wakebeam_alarm_channel"
        const val NOTIFICATION_ID = 1001
        const val ACTION_START_ALARM = "com.example.wakebeam.ACTION_START_ALARM"
        const val ACTION_STOP_ALARM = "com.example.wakebeam.ACTION_STOP_ALARM"

        const val EXTRA_SOUND_NAME = "soundName"
        const val EXTRA_TITLE = "title"
        const val EXTRA_BODY = "body"
        const val EXTRA_ALARM_ID = "alarmId"

        const val PREFS_NAME = "wakebeam_alarm_prefs"
        const val KEY_IS_ALARM_ACTIVE = "isAlarmActive"
        const val KEY_SOUND_NAME = "soundName"
        const val KEY_TITLE = "title"
        const val KEY_BODY = "body"
        const val KEY_ALARM_ID = "alarmId"
        const val KEY_NEXT_TRIGGER = "nextTriggerMillis"

        private const val TWO_MINUTES_MS = 120_000L
    }

    private var mediaPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private val handler = Handler(Looper.getMainLooper())

    private var currentAlarmId: Int = 0
    private var currentSoundName: String = "dennish18_biohazard_alarm_143105"
    private var currentTitle: String = "Wakebeam Alarm"
    private var currentBody: String = "Waktunya bangun!"

    private val pauseRunnable = Runnable {
        handleTwoMinuteTimeout()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP_ALARM) {
            stopAlarmCompletely()
            return START_NOT_STICKY
        }

        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        currentAlarmId = intent?.getIntExtra(EXTRA_ALARM_ID, prefs.getInt(KEY_ALARM_ID, 0)) ?: 0
        currentSoundName = intent?.getStringExtra(EXTRA_SOUND_NAME)
            ?: prefs.getString(KEY_SOUND_NAME, "dennish18_biohazard_alarm_143105")
            ?: "dennish18_biohazard_alarm_143105"
        currentTitle = intent?.getStringExtra(EXTRA_TITLE)
            ?: prefs.getString(KEY_TITLE, "Wakebeam Alarm")
            ?: "Wakebeam Alarm"
        currentBody = intent?.getStringExtra(EXTRA_BODY)
            ?: prefs.getString(KEY_BODY, "Waktunya bangun!")
            ?: "Waktunya bangun!"

        prefs.edit().putBoolean(KEY_IS_ALARM_ACTIVE, true).apply()

        createNotificationChannel()
        startForeground(NOTIFICATION_ID, buildNotification(currentTitle, currentBody))

        acquireWakeLock()
        startAlarmAudio(currentSoundName)
        startVibration()

        handler.removeCallbacks(pauseRunnable)
        handler.postDelayed(pauseRunnable, TWO_MINUTES_MS)

        return START_STICKY
    }

    private fun acquireWakeLock() {
        releaseWakeLock()
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "wakebeam:AlarmWakeLock"
        ).apply {
            acquire(TWO_MINUTES_MS + 10_000L)
        }
    }

    private fun releaseWakeLock() {
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Exception) {
        } finally {
            wakeLock = null
        }
    }

    private fun startAlarmAudio(soundName: String) {
        stopAlarmAudio()
        val sanitized = soundName.lowercase().replace("-", "_").substringBeforeLast(".")
        var resId = resources.getIdentifier(sanitized, "raw", packageName)
        if (resId == 0) {
            resId = resources.getIdentifier("dennish18_biohazard_alarm_143105", "raw", packageName)
        }
        if (resId == 0) return

        try {
            val uri = Uri.parse("android.resource://$packageName/$resId")
            mediaPlayer = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                setDataSource(applicationContext, uri)
                isLooping = true
                prepare()
                start()
            }
        } catch (_: Exception) {
            stopAlarmAudio()
        }
    }

    private fun stopAlarmAudio() {
        try {
            mediaPlayer?.let {
                if (it.isPlaying) {
                    it.stop()
                }
                it.release()
            }
        } catch (_: Exception) {
        } finally {
            mediaPlayer = null
        }
    }

    private fun startVibration() {
        stopVibration()
        vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        val pattern = longArrayOf(0, 800, 400, 800, 400)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(pattern, 0)
        }
    }

    private fun stopVibration() {
        try {
            vibrator?.cancel()
        } catch (_: Exception) {
        } finally {
            vibrator = null
        }
    }

    private fun handleTwoMinuteTimeout() {
        stopAlarmAudio()
        stopVibration()

        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val isActive = prefs.getBoolean(KEY_IS_ALARM_ACTIVE, false)
        if (isActive) {
            val nextTrigger = System.currentTimeMillis() + TWO_MINUTES_MS
            prefs.edit().putLong(KEY_NEXT_TRIGGER, nextTrigger).apply()
            scheduleNextCycle(nextTrigger)
        }

        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun scheduleNextCycle(triggerAtMillis: Long) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_ALARM
            putExtra(EXTRA_ALARM_ID, currentAlarmId)
            putExtra(EXTRA_SOUND_NAME, currentSoundName)
            putExtra(EXTRA_TITLE, currentTitle)
            putExtra(EXTRA_BODY, currentBody)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            currentAlarmId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        } else {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        }
    }

    private fun stopAlarmCompletely() {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_IS_ALARM_ACTIVE, false).apply()

        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_ALARM
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            currentAlarmId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)

        handler.removeCallbacksAndMessages(null)
        stopAlarmAudio()
        stopVibration()
        releaseWakeLock()

        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Wakebeam Alarm",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifikasi prioritas tinggi untuk alarm Wakebeam"
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                setSound(null, null)
                enableVibration(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(title: String, body: String): Notification {
        val fullScreenIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val fullScreenPendingIntent = PendingIntent.getActivity(
            this,
            0,
            fullScreenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(this, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_STOP_ALARM
            putExtra(EXTRA_ALARM_ID, currentAlarmId)
        }
        val stopPendingIntent = PendingIntent.getBroadcast(
            this,
            1,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setFullScreenIntent(fullScreenPendingIntent, true)
            .addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                "Matikan Alarm",
                stopPendingIntent
            )
            .build()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        stopAlarmAudio()
        stopVibration()
        releaseWakeLock()
        super.onDestroy()
    }
}
