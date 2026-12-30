package app.heymey.heymey_mobile

import android.content.Context
import android.content.pm.ApplicationInfo
import io.sentry.SentryEvent
import io.sentry.android.core.SentryAndroid

/**
 * Android's half of crash reporting: crashes in Kotlin, Java and native code, and "app not responding". Off unless the
 * build has SENTRY_DSN. Started here and not from Dart, because reports of these crashes never pass through Dart and
 * must be cleaned here. The rules match lib/src/diagnostics/sentry_reporter.dart.
 */
object CrashReports {
    private var started = false

    fun start(context: Context) {
        val dsn = context.getString(R.string.sentry_dsn)
        if (started || dsn.isEmpty()) return
        started = true
        // A wrong DSN must never stop the app from opening.
        runCatching {
            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            @Suppress("DEPRECATION")
            val build = info.versionCode.toString()
            SentryAndroid.init(context) { o ->
                o.dsn = dsn
                o.release = "${info.versionName}+$build"
                o.dist = build
                o.environment = if (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0) "debug" else "production"
                o.isSendDefaultPii = false
                o.maxBreadcrumbs = 0
                o.enableAllAutoBreadcrumbs(false)
                o.isEnableAutoSessionTracking = false
                o.tracesSampleRate = null
                o.isAttachScreenshot = false
                o.isAttachViewHierarchy = false
                o.isSendClientReports = false
                o.sessionReplay.sessionSampleRate = null
                o.sessionReplay.onErrorSampleRate = null
                o.setBeforeBreadcrumb { _, _ -> null }
                o.setBeforeSend { event, _ -> clean(event) }
            }
        }
    }

    private fun clean(event: SentryEvent): SentryEvent {
        event.user = null
        event.request = null
        event.breadcrumbs = null
        event.serverName = null
        event.transaction = null
        event.contexts.device?.apply {
            id = null
            name = null
        }
        event.contexts.app?.deviceAppHash = null
        event.message?.apply {
            formatted = formatted?.let(::scrub)
            message = message?.let(::scrub)
            params = null
        }
        event.exceptions?.forEach { e -> e.value = e.value?.let(::scrub) }
        return event
    }

    /** The same rules, in the same order, as `scrubText` in dart/hm_core/lib/src/diagnostics/scrub.dart. */
    internal fun scrub(input: String): String =
        RULES.fold(input.trimStart().lineSequence().first().trimEnd().take(300)) { s, (rule, with) ->
            rule.replace(s, with)
        }

    private val RULES = listOf(
        Regex("""\b([a-z][a-z0-9+.-]*)://[^\s"'<>)]*""", RegexOption.IGNORE_CASE) to "$1://[link]",
        Regex("""[^\s@"'<>(),;:=]+@[^\s@"'<>(),;]+""") to "[email]",
        Regex("""\bBearer\s+\S+""", RegexOption.IGNORE_CASE) to "[token]",
        Regex("""\beyJ[\w-]+(?:\.[\w-]*)*""") to "[token]",
        Regex("""\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b""", RegexOption.IGNORE_CASE) to "[id]",
        Regex("""(/[\w\-./\[\]]+)\?[^\s"'<>)]+""") to "$1?[query]",
        Regex("""\+?\d(?:[ -]?\d){5,}""") to "[number]",
    )
}
