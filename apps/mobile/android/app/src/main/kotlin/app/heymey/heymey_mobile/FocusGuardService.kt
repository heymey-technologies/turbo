package app.heymey.heymey_mobile

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper

/**
 * Foreground service that keeps a focus session distraction-free (BOLT-0134, ADR 0015).
 * Every 800 ms it reads the latest app moved to the front (Usage Access). If that app is on the block list,
 * it brings HeyMey back to the front. It shows an ongoing notification and stops itself when the session ends.
 * Never blocked: HeyMey, phone, messages, maps, payment apps, home screen, system UI and Settings (essentialPackagesOf).
 */
class FocusGuardService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var blocked: Set<String> = emptySet()
    private var endsAt = 0L
    private var lastPulled = 0L

    private val tick = object : Runnable {
        override fun run() {
            if (System.currentTimeMillis() >= endsAt) {
                stopSelf()
                return
            }
            check()
            handler.postDelayed(this, 800)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        blocked = (intent?.getStringArrayExtra(EXTRA_BLOCKED_LIST)?.toSet() ?: emptySet()) - MainActivity.essentialPackagesOf(this)
        endsAt = intent?.getLongExtra(EXTRA_ENDS_AT, 0L) ?: 0L
        val subject = intent?.getStringExtra(EXTRA_SUBJECT) ?: "Study"
        val note = notification(subject)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(NOTIFICATION_ID, note, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, note)
        }
        running = true
        handler.removeCallbacks(tick)
        handler.post(tick)
        return START_REDELIVER_INTENT
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        running = false
        super.onDestroy()
    }


    /** The package most recently brought to the front in the last 10 seconds, or null. */
    private fun foregroundPackage(): String? {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        val events = usm.queryEvents(now - 10_000, now)
        val e = UsageEvents.Event()
        var latest: String? = null
        var latestAt = 0L
        while (events.hasNextEvent()) {
            events.getNextEvent(e)
            val resumed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                e.eventType == UsageEvents.Event.ACTIVITY_RESUMED
            } else {
                @Suppress("DEPRECATION")
                e.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND
            }
            if (resumed && e.timeStamp >= latestAt) {
                latest = e.packageName
                latestAt = e.timeStamp
            }
        }
        return latest
    }

    private fun check() {
        val pkg = foregroundPackage() ?: return
        if (pkg !in blocked) return
        val now = System.currentTimeMillis()
        if (now - lastPulled < 1500) return
        lastPulled = now
        val back = Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_BLOCKED, pkg)
        startActivity(back)
    }

    private fun notification(subject: String): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Focus sessions", NotificationManager.IMPORTANCE_LOW).apply {
                    description = "Shows while HeyMey keeps distracting apps closed during a focus session."
                },
            )
        }
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("Focus: $subject")
            .setContentText("Your blocked apps stay closed until the session ends.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .setContentIntent(open)
            .build()
    }

    companion object {
        const val EXTRA_BLOCKED_LIST = "blocked_list"
        const val EXTRA_ENDS_AT = "endsAt"
        const val EXTRA_SUBJECT = "subject"
        const val EXTRA_BLOCKED = "focus_blocked"
        private const val ACTION_STOP = "app.heymey.focus.STOP"
        private const val CHANNEL_ID = "focus"
        private const val NOTIFICATION_ID = 4711

        @Volatile
        var running = false

        fun start(context: Context, blocked: Array<String>, endsAt: Long, subject: String) {
            val i = Intent(context, FocusGuardService::class.java)
                .putExtra(EXTRA_BLOCKED_LIST, blocked)
                .putExtra(EXTRA_ENDS_AT, endsAt)
                .putExtra(EXTRA_SUBJECT, subject)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(i) else context.startService(i)
        }

        fun stop(context: Context) {
            context.startService(Intent(context, FocusGuardService::class.java).setAction(ACTION_STOP))
        }
    }
}
