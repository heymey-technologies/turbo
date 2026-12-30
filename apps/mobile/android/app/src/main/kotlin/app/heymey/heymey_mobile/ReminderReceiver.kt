package app.heymey.heymey_mobile

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar
import java.util.TimeZone

/**
 * The daily study reminder (release 2.3). The learner picks the time in Settings; Flutter schedules it through
 * the "app.heymey/notify" channel. AlarmManager wakes this receiver once a day (inexact, so Android can batch it
 * with other alarms and save battery), and it posts one plain notification. Tapping it opens the app at the
 * route saved with the alarm, such as /today. Nothing leaves the phone.
 */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!manager.areNotificationsEnabled()) return
        val title = intent.getStringExtra(EXTRA_TITLE) ?: return
        val body = intent.getStringExtra(EXTRA_BODY) ?: ""
        val route = intent.getStringExtra(EXTRA_ROUTE) ?: "/today"
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Study reminder", NotificationManager.IMPORTANCE_DEFAULT)
                    .apply { description = "One reminder a day at the time you chose" },
            )
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(
            context,
            REQUEST_OPEN,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(MainActivity.EXTRA_ROUTE, route)
                .putExtra(MainActivity.EXTRA_SOURCE, "reminder"),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        builder.setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(open)
            .setAutoCancel(true)
        manager.notify(NOTIFICATION_ID, builder.build())
    }

    companion object {
        const val CHANNEL_ID = "study_reminder"
        const val EXTRA_TITLE = "title"
        const val EXTRA_BODY = "body"
        const val EXTRA_ROUTE = "route"
        private const val NOTIFICATION_ID = 7301
        private const val REQUEST_ALARM = 7302
        private const val REQUEST_OPEN = 7303

        private fun pending(context: Context, title: String, body: String, route: String): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                REQUEST_ALARM,
                Intent(context, ReminderReceiver::class.java)
                    .putExtra(EXTRA_TITLE, title)
                    .putExtra(EXTRA_BODY, body)
                    .putExtra(EXTRA_ROUTE, route),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )

        /** Schedules (or moves) the daily reminder to [minuteOfDay] in India time. */
        fun schedule(context: Context, minuteOfDay: Int, title: String, body: String, route: String): Boolean {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val at = Calendar.getInstance(TimeZone.getTimeZone("Asia/Kolkata")).apply {
                set(Calendar.HOUR_OF_DAY, minuteOfDay / 60)
                set(Calendar.MINUTE, minuteOfDay % 60)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
            }
            alarms.setInexactRepeating(
                AlarmManager.RTC_WAKEUP,
                at.timeInMillis,
                AlarmManager.INTERVAL_DAY,
                pending(context, title, body, route),
            )
            return true
        }

        fun cancel(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val alarm = pending(context, "", "", "")
            alarms.cancel(alarm)
            // Also dropped here, so isScheduled is true only while the reminder is on.
            alarm.cancel()
        }

        /** Whether the learner's own daily reminder is set on this phone. */
        fun isScheduled(context: Context): Boolean =
            PendingIntent.getBroadcast(
                context,
                REQUEST_ALARM,
                Intent(context, ReminderReceiver::class.java),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_NO_CREATE,
            ) != null
    }
}
