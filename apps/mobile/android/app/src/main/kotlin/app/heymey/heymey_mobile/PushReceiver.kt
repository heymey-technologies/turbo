package app.heymey.heymey_mobile

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Shows a push that carries only a template key. Firebase draws a push itself when the server sends a title and a
 * body with it (planned nudges); exam news, the Sunday Report, new followers and the study reminder come without
 * words, so nothing would appear while the app is closed. No Flutter engine is started for this.
 *
 * A tap opens the app at the route saved with the notification, the same way the daily reminder does.
 */
class PushReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val extras = intent.extras ?: return
        // On screen: Flutter shows it inside the app (PushHost).
        if (MainActivity.visible) return
        // Firebase draws this one.
        if (extras.keySet().any { it.startsWith("gcm.n.") || it.startsWith("gcm.notification.") }) return
        val key = extras.getString("templateKey") ?: return
        val alert = when (key.substringBefore(':')) {
            "exam_alert" -> Alert(
                "New exam alert",
                "There is official news about one of your exams.",
                "/alerts",
            )
            "readiness.sunday_report" -> Alert(
                "Your Sunday Report is ready",
                "See how your week of study went.",
                "/reports",
            )
            "social.new_follower" -> Alert("New follower", "Someone started following you.", "/notices")
            // One reminder a day: the learner's own reminder on this phone wins.
            "study.reminder" ->
                if (ReminderReceiver.isScheduled(context)) {
                    null
                } else {
                    Alert("Time for your study session", "Your next step is ready. Even 2 minutes counts.", "/today")
                }
            else -> null
        } ?: return
        show(context, key, alert)
    }

    private class Alert(val title: String, val body: String, val route: String)

    private fun show(context: Context, key: String, alert: Alert) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!manager.areNotificationsEnabled()) return
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createChannel(context)
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        // The same alert twice replaces itself; two different exam alerts both stay.
        val id = key.hashCode()
        val open = PendingIntent.getActivity(
            context,
            id,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(MainActivity.EXTRA_ROUTE, "${alert.route}?from=push"),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        builder.setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(alert.title)
            .setContentText(alert.body)
            .setContentIntent(open)
            .setAutoCancel(true)
        manager.notify(id, builder.build())
    }

    companion object {
        /** Also named in AndroidManifest.xml, for the pushes Firebase draws. */
        private const val CHANNEL_ID = "alerts"

        /** Builds without Firebase values get no push, so they get no extra channel in the phone's settings either. */
        fun createChannelIfUsed(context: Context) {
            val firebase = context.resources.getIdentifier("google_app_id", "string", context.packageName)
            if (firebase != 0) createChannel(context)
        }

        private fun createChannel(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Exam news and alerts", NotificationManager.IMPORTANCE_DEFAULT)
                    .apply { description = "Exam news, your Sunday Report and other alerts you turned on" },
            )
        }
    }
}
