package com.sakeenah.sakeenah

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences

/**
 * Turns on priority-only Do Not Disturb during the prayer windows computed in Dart.
 *
 * Only one alarm is pending at a time. Every wake-up (alarm, reboot, clock change, app update)
 * runs [sync], which compares the clock with the stored windows, so a missed alarm heals itself.
 */
object SilentMode {
    private const val WINDOWS = "windows"
    private const val PREVIOUS = "previous"
    private const val HANDLED = "handled"
    private const val MODE = NotificationManager.INTERRUPTION_FILTER_PRIORITY

    private fun prefs(c: Context): SharedPreferences = c.getSharedPreferences("silent_mode", Context.MODE_PRIVATE)

    private fun load(c: Context): List<Pair<Long, Long>> =
        prefs(c).getString(WINDOWS, "")!!.split(';').filter { it.isNotEmpty() }
            .map { it.substringBefore(',').toLong() to it.substringAfter(',').toLong() }

    /**
     * Dart only sends future windows. One that is running now is kept, unless the feature was
     * switched off (empty list), in which case the sound is restored immediately.
     */
    fun store(c: Context, windows: List<Pair<Long, Long>>) {
        val now = System.currentTimeMillis()
        val running = if (windows.isEmpty()) emptyList() else load(c).filter { now >= it.first && now < it.second }
        prefs(c).edit().putString(WINDOWS, (running + windows).joinToString(";") { "${it.first},${it.second}" }).apply()
        sync(c)
    }

    fun sync(c: Context) {
        val manager = c.getSystemService(NotificationManager::class.java)
        val p = prefs(c)
        val now = System.currentTimeMillis()
        val windows = load(c).filter { it.second > now }
        val current = windows.firstOrNull { now >= it.first }
        val previous = p.getInt(PREVIOUS, 0) // 0 means silent mode is not ours right now

        if (manager.isNotificationPolicyAccessGranted) {
            if (current != null && previous == 0 && p.getLong(HANDLED, 0) != current.first) {
                // Act once per window, so a user who turns the sound back on is not overruled.
                val edit = p.edit().putLong(HANDLED, current.first)
                // If the user already had Do Not Disturb on, there is nothing to change or restore.
                if (manager.currentInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_ALL) {
                    manager.setInterruptionFilter(MODE)
                    edit.putInt(PREVIOUS, NotificationManager.INTERRUPTION_FILTER_ALL)
                }
                edit.apply()
            } else if (current == null && previous != 0) {
                // Restore only what we set; any other value is the user's own choice.
                if (manager.currentInterruptionFilter == MODE) manager.setInterruptionFilter(previous)
                p.edit().remove(PREVIOUS).apply()
            }
        } else if (previous != 0) {
            p.edit().remove(PREVIOUS).apply()
        }
        schedule(c, current?.second ?: windows.firstOrNull()?.first)
    }

    private fun schedule(c: Context, at: Long?) {
        val alarms = c.getSystemService(AlarmManager::class.java)
        val intent = PendingIntent.getBroadcast(
            c, 1, Intent(c, SilentReceiver::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        when {
            at == null -> alarms.cancel(intent)
            canScheduleExact(c) -> alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            else -> alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
        }
    }
}

class SilentReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = SilentMode.sync(context)
}
