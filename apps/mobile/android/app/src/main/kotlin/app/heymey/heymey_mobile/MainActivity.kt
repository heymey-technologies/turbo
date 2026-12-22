package app.heymey.heymey_mobile

import android.Manifest
import android.app.Activity
import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.CalendarContract
import android.provider.Settings
import androidx.core.content.FileProvider
import android.view.WindowManager
import android.provider.Telephony
import android.telecom.TelecomManager
import android.util.LruCache
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

/**
 * Study Timer app blocking (BOLT-0134, ADR 0015). Flutter talks to this over the "app.heymey/focus" channel:
 * permissions (Usage Access, Display over other apps), the list of launchable apps, app icons, and start/stop of
 * FocusGuardService. The block list never leaves the phone.
 *
 * Installed apps come with label, package, Android's own category and whether the app is essential (never blockable).
 * Icons are fetched one at a time as rows scroll into view: 96 px PNGs, cached in memory and on disk per app version.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var secureChannel: MethodChannel? = null
    private var notifyChannel: MethodChannel? = null
    private var pendingNotify: MethodChannel.Result? = null

    /** The route of the notification that started the app, until Flutter takes it. */
    private var launchRoute: String? = null

    /** Android 14+: told when the screen is captured while a protected screen (Expo Challenge) is open. */
    private val captureCallback: Any? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            Activity.ScreenCaptureCallback { secureChannel?.invokeMethod("captured", null) }
        } else {
            null
        }
    private var captureRegistered = false
    private val worker = Executors.newFixedThreadPool(2)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val iconMemory = object : LruCache<String, ByteArray>(4 * 1024 * 1024) {
        override fun sizeOf(key: String, value: ByteArray) = value.size
    }

    /** Runs [work] off the UI thread and answers on it, so a phone with hundreds of apps never stutters. */
    private fun <T> background(result: MethodChannel.Result, work: () -> T) {
        worker.execute {
            val out = runCatching(work)
            mainHandler.post {
                out.fold({ result.success(it) }, { result.error("focus_error", it.message, null) })
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Passkeys are offered from Android 11 only, so the app asks for the API level.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "heymey/device").setMethodCallHandler { call, result ->
            if (call.method == "sdkInt") result.success(Build.VERSION.SDK_INT) else result.notImplemented()
        }
        // In-app updates (sideload build): where to save the APK, whether Android allows installing it from HeyMey,
        // the settings page for that, and the install screen. Files live in the app's own cache, shared through a
        // FileProvider, so no storage permission is needed.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, INSTALLER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "updateDir" -> result.success(File(cacheDir, UPDATE_DIR).apply { mkdirs() }.absolutePath)
                "canInstall" -> result.success(
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls(),
                )
                "openInstallSettings" -> {
                    val open = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    result.success(runCatching { startActivity(open) }.isSuccess)
                }
                // Who installed the app ("com.android.vending" for Google Play), so the update prompt can point to Play.
                "installSource" -> result.success(
                    runCatching {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                            packageManager.getInstallSourceInfo(packageName).installingPackageName
                        } else {
                            @Suppress("DEPRECATION")
                            packageManager.getInstallerPackageName(packageName)
                        }
                    }.getOrNull(),
                )
                "install" -> result.success(installApk(call.argument<String>("path")))
                else -> result.notImplemented()
            }
        }
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(true)
                "hasUsageAccess" -> result.success(hasUsageAccess())
                "openUsageAccess" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                }
                "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this))
                "openOverlaySettings" -> {
                    startActivity(
                        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(true)
                }
                "installedApps" -> background(result) { launchableApps() }
                "appIcon" -> {
                    val pkg = call.argument<String>("package")
                    if (pkg == null) result.success(null) else background(result) { appIcon(pkg) }
                }
                "start" -> {
                    val essential = essentialPackagesOf(this)
                    val blocked = (call.argument<List<String>>("blocked") ?: emptyList())
                        .filterNot { it in essential }
                        .toTypedArray()
                    val endsAt = call.argument<Number>("endsAt")?.toLong() ?: 0L
                    val subject = call.argument<String>("subject") ?: "Study"
                    if (!hasUsageAccess() || !Settings.canDrawOverlays(this)) {
                        result.success(false)
                    } else {
                        FocusGuardService.start(this, blocked, endsAt, subject)
                        result.success(true)
                    }
                }
                "stop" -> {
                    FocusGuardService.stop(this)
                    result.success(true)
                }
                "isRunning" -> result.success(FocusGuardService.running)
                else -> result.notImplemented()
            }
        }
        // "Add to calendar" (Phase 5): opens the phone's calendar app with the entry filled in. The user saves it
        // there, so HeyMey needs no calendar permission and never reads the calendar.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CALENDAR_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "insert") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val intent = Intent(Intent.ACTION_INSERT)
                .setData(CalendarContract.Events.CONTENT_URI)
                .putExtra(CalendarContract.Events.TITLE, call.argument<String>("title") ?: "Study")
                .putExtra(CalendarContract.Events.DESCRIPTION, call.argument<String>("description") ?: "")
                .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, call.argument<Number>("begin")?.toLong() ?: 0L)
                .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, call.argument<Number>("end")?.toLong() ?: 0L)
                .putExtra(CalendarContract.EXTRA_EVENT_ALL_DAY, call.argument<Boolean>("allDay") ?: false)
            try {
                startActivity(intent)
                result.success(true)
            } catch (e: ActivityNotFoundException) {
                result.success(false)
            }
        }
        // Notices while the app is open (r22): a plain system notification, such as "Kavi started following you".
        // With the app closed the push does this job, so nothing runs in the background here.
        // Release 2.3: the permission is asked only from the explainer Flutter shows after a first win, and the
        // daily study reminder is scheduled here. A tapped notification opens the route it carries.
        val notify = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFY_CHANNEL)
        notifyChannel = notify
        notify.setMethodCallHandler { call, result ->
            when (call.method) {
                "show" -> result.success(
                    showNotice(
                        call.argument<Number>("id")?.toInt() ?: 0,
                        call.argument<String>("title") ?: "",
                        call.argument<String>("body") ?: "",
                    ),
                )
                "permission" -> result.success(notifyPermission())
                "request" -> requestNotify(result)
                "openSettings" -> {
                    val open = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    } else {
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                    }
                    result.success(runCatching { startActivity(open) }.isSuccess)
                }
                "scheduleDaily" -> result.success(
                    ReminderReceiver.schedule(
                        this,
                        call.argument<Number>("minute")?.toInt() ?: (19 * 60),
                        call.argument<String>("title") ?: "",
                        call.argument<String>("body") ?: "",
                        call.argument<String>("route") ?: "/today",
                    ),
                )
                "cancelDaily" -> {
                    ReminderReceiver.cancel(this)
                    result.success(true)
                }
                "takeLaunchRoute" -> {
                    val route = launchRoute
                    launchRoute = null
                    result.success(route)
                }
                else -> result.notImplemented()
            }
        }
        captureRoute(intent)
        // Expo Challenge (release 2.1): FLAG_SECURE blocks screenshots and screen recording while the challenge is
        // open; on Android 14+ a capture attempt is also reported to Flutter, which counts it for the server.
        val secure = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_CHANNEL)
        secureChannel = secure
        secure.setMethodCallHandler { call, result ->
            if (call.method != "setSecure") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val on = call.argument<Boolean>("on") ?: false
            runOnUiThread {
                if (on) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                setCaptureCallback(on)
                result.success(true)
            }
        }
        reportBlocked(intent)
    }

    /** Opens Android's install screen for a downloaded update. Only files in our own update folder are accepted. */
    private fun installApk(path: String?): Boolean {
        if (path == null) return false
        val dir = File(cacheDir, UPDATE_DIR).canonicalFile
        val file = File(path).canonicalFile
        if (file.parentFile != dir || !file.isFile) return false
        return try {
            val uri = FileProvider.getUriForFile(this, "$packageName.updates", file)
            val intent = Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: IllegalArgumentException) {
            false
        }
    }

    /** "granted", "denied" or "prompt" (Android 13+ and not asked yet). */
    private fun notifyPermission(): String {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            val asked = getPreferences(Context.MODE_PRIVATE).getBoolean(PREF_NOTIFY_ASKED, false)
            // After one refusal Android may still show the prompt once more; after two it stops, and only
            // the phone's settings can turn notifications on.
            return if (!asked || shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)) {
                "prompt"
            } else {
                "denied"
            }
        }
        return if (manager.areNotificationsEnabled()) "granted" else "denied"
    }

    private fun requestNotify(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || notifyPermission() != "prompt") {
            result.success(notifyPermission())
            return
        }
        pendingNotify?.success(notifyPermission())
        pendingNotify = result
        getPreferences(Context.MODE_PRIVATE).edit().putBoolean(PREF_NOTIFY_ASKED, true).apply()
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFY_PERMISSION_REQUEST)
    }

    @Deprecated("Deprecated in Java")
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFY_PERMISSION_REQUEST) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingNotify?.success(if (granted) "granted" else "denied")
            pendingNotify = null
        }
    }

    /** A notification tap carries the route to open. Cold start: Flutter asks for it; warm: we tell Flutter. */
    private fun captureRoute(intent: Intent?) {
        val route = intent?.getStringExtra(EXTRA_ROUTE) ?: return
        intent.removeExtra(EXTRA_ROUTE)
        if (!route.startsWith("/")) return
        val ch = notifyChannel
        if (ch == null) {
            launchRoute = route
        } else {
            ch.invokeMethod("tap", route, object : MethodChannel.Result {
                override fun success(result: Any?) {}
                override fun error(code: String, message: String?, details: Any?) { launchRoute = route }
                override fun notImplemented() { launchRoute = route }
            })
        }
    }

    /** Shows one notification. Returns false when the phone has not allowed notifications; it never asks here. */
    private fun showNotice(id: Int, title: String, body: String): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!manager.areNotificationsEnabled()) return false
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(NOTICE_CHANNEL_ID, "People", NotificationManager.IMPORTANCE_DEFAULT)
                    .apply { description = "New followers" },
            )
            Notification.Builder(this, NOTICE_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        builder.setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(open)
            .setAutoCancel(true)
        manager.notify(id, builder.build())
        return true
    }

    private fun setCaptureCallback(on: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        val cb = captureCallback as Activity.ScreenCaptureCallback
        if (on && !captureRegistered) {
            registerScreenCaptureCallback(mainExecutor, cb)
            captureRegistered = true
        } else if (!on && captureRegistered) {
            unregisterScreenCaptureCallback(cb)
            captureRegistered = false
        }
    }

    override fun onStop() {
        // The callback is registered only while the activity is started (Android requires it).
        if (captureRegistered && Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            unregisterScreenCaptureCallback(captureCallback as Activity.ScreenCaptureCallback)
            captureRegistered = false
            restoreCapture = true
        }
        super.onStop()
    }

    private var restoreCapture = false

    override fun onStart() {
        super.onStart()
        if (restoreCapture) {
            restoreCapture = false
            setCaptureCallback(true)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        reportBlocked(intent)
        captureRoute(intent)
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }

    /** The guard brought us back from a blocked app: tell Flutter which one, so it can say "Back to focus". */
    private fun reportBlocked(intent: Intent?) {
        val pkg = intent?.getStringExtra(FocusGuardService.EXTRA_BLOCKED) ?: return
        intent.removeExtra(FocusGuardService.EXTRA_BLOCKED)
        val label = try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(pkg, 0)).toString()
        } catch (e: PackageManager.NameNotFoundException) {
            pkg
        }
        channel?.invokeMethod("blocked", mapOf("package" to pkg, "label" to label))
    }

    private fun hasUsageAccess(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun launchableApps(): List<Map<String, Any>> {
        val pm = packageManager
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val essential = essentialPackagesOf(this)
        return pm.queryIntentActivities(launcher, 0)
            .asSequence()
            .map { it.activityInfo }
            .filter { it.packageName != packageName }
            .distinctBy { it.packageName }
            .map { info ->
                val category = androidCategory(info.applicationInfo)
                mapOf(
                    "package" to info.packageName,
                    "label" to info.loadLabel(pm).toString(),
                    "category" to category,
                    "essential" to (info.packageName in essential || category == "maps"),
                )
            }
            .sortedBy { (it["label"] as String).lowercase() }
            .toList()
    }

    /** Android's own app category, used when the server list does not know an app. */
    private fun androidCategory(app: ApplicationInfo): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            @Suppress("DEPRECATION")
            return if (app.flags and ApplicationInfo.FLAG_IS_GAME != 0) "games" else "other"
        }
        return when (app.category) {
            ApplicationInfo.CATEGORY_GAME -> "games"
            ApplicationInfo.CATEGORY_SOCIAL -> "social"
            ApplicationInfo.CATEGORY_VIDEO -> "video"
            ApplicationInfo.CATEGORY_MAPS -> "maps"
            else -> "other"
        }
    }

    /** The app's icon as a 96 px PNG, or null when the app is gone. Cached per app version, in memory and on disk. */
    private fun appIcon(pkg: String): ByteArray? {
        val pm = packageManager
        val stamp = try {
            pm.getPackageInfo(pkg, 0).lastUpdateTime
        } catch (e: PackageManager.NameNotFoundException) {
            return null
        }
        val key = "$pkg@$stamp"
        iconMemory.get(key)?.let { return it }
        val dir = File(cacheDir, "focus_icons").apply { mkdirs() }
        val file = File(dir, "$pkg-$stamp.png")
        if (file.isFile) {
            return file.readBytes().also { iconMemory.put(key, it) }
        }
        val drawable = try {
            pm.getApplicationIcon(pkg)
        } catch (e: PackageManager.NameNotFoundException) {
            return null
        }
        val bitmap = Bitmap.createBitmap(ICON_PX, ICON_PX, Bitmap.Config.ARGB_8888)
        drawable.setBounds(0, 0, ICON_PX, ICON_PX)
        drawable.draw(Canvas(bitmap))
        val bytes = ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            out.toByteArray()
        }
        bitmap.recycle()
        // Drop icons of older versions of this app, then keep the new one.
        dir.listFiles { f -> f.name.startsWith("$pkg-") }?.forEach { it.delete() }
        runCatching { file.writeBytes(bytes) }
        iconMemory.put(key, bytes)
        return bytes
    }

    companion object {
        const val CHANNEL = "app.heymey/focus"
        const val INSTALLER_CHANNEL = "app.heymey/installer"
        private const val UPDATE_DIR = "updates"
        const val CALENDAR_CHANNEL = "app.heymey/calendar"
        const val SECURE_CHANNEL = "app.heymey/secure"
        const val NOTIFY_CHANNEL = "app.heymey/notify"
        private const val NOTICE_CHANNEL_ID = "people"
        private const val NOTIFY_PERMISSION_REQUEST = 4101
        private const val PREF_NOTIFY_ASKED = "notify_asked"
        const val EXTRA_ROUTE = "app.heymey.route"
        const val EXTRA_SOURCE = "app.heymey.source"
        private const val ICON_PX = 96

        /** Never blocked, whatever the list says. Kept in step with ESSENTIAL_PACKAGES in the focus module. */
        private val ESSENTIAL = setOf(
            "com.android.settings", "com.android.systemui", "com.android.phone", "com.android.dialer",
            "com.google.android.dialer", "com.samsung.android.dialer", "com.android.contacts",
            "com.google.android.contacts", "com.android.mms", "com.google.android.apps.messaging",
            "com.samsung.android.messaging", "com.google.android.apps.maps", "com.google.android.apps.nbu.paisa.user",
            "net.one97.paytm", "com.phonepe.app", "in.org.npci.upiapp", "com.sbi.lotusintouch",
            "com.csam.icici.bank.imobile", "com.snapwork.hdfc", "com.axis.mobile",
        )

        /** HeyMey, the home screen, the default phone and messages apps, plus the fixed list above. */
        fun essentialPackagesOf(context: Context): Set<String> {
            val out = ESSENTIAL.toMutableSet()
            out.add(context.packageName)
            val home = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
            context.packageManager.queryIntentActivities(home, 0).forEach { out.add(it.activityInfo.packageName) }
            val telecom = context.getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            telecom?.defaultDialerPackage?.let { out.add(it) }
            Telephony.Sms.getDefaultSmsPackage(context)?.let { out.add(it) }
            return out
        }
    }
}
