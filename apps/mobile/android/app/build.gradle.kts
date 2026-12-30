import java.util.Base64
import java.util.Properties

// Release signing: android/key.properties (local) or ANDROID_KEYSTORE_* env vars (CI). Without them, release
// builds fall back to the debug key so `flutter run --release` keeps working. See android/SIGNING.md.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
fun signingValue(prop: String, env: String): String? =
    (keyProps.getProperty(prop) ?: System.getenv(env))?.takeIf { it.isNotBlank() }
val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val hasReleaseKey = releaseStoreFile != null && file(releaseStoreFile).exists()

// The values passed as --dart-define reach Gradle too: a comma-separated list of base64 "NAME=value". Crash reports and
// pushes are partly Android code that runs while Flutter does not, so those few public ids become string resources.
val dartDefines: Map<String, String> = (findProperty("dart-defines") as String?).orEmpty()
    .split(",").filter { it.isNotBlank() }
    .map { String(Base64.getDecoder().decode(it)).split("=", limit = 2) }
    .filter { it.size == 2 && it[1].isNotBlank() }
    .associate { it[0] to it[1] }

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.heymey.heymey_mobile"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent once the app is on Google Play. Kept as the sideload beta's id so installed betas upgrade in place.
        applicationId = "app.heymey.heymey_mobile"
        // Android 7.0+: budget phones still in use; every plugin in the app supports it.
        minSdk = 24
        // Google Play's target API requirement (docs/playstore/README.md, "Target API").
        targetSdk = 36
        // CI passes --build-number from tools/release/version-code.sh (minutes since 2026-01-01 UTC), so every build,
        // sideload APK or Play bundle, is higher than the one before. CI also passes
        // -P force-version-code-ignoring-abi=true so split APKs keep the bundle's code.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Empty = no crash reporting (CrashReports.kt).
        resValue("string", "sentry_dsn", dartDefines["SENTRY_DSN"].orEmpty())
        // The names Firebase looks up when Android starts the app for a push. All four or none: with none, Firebase
        // stays off. This replaces google-services.json and its Gradle plugin.
        val firebase = mapOf(
            "google_app_id" to dartDefines["FIREBASE_APP_ID"],
            "google_api_key" to dartDefines["FIREBASE_API_KEY"],
            "gcm_defaultSenderId" to dartDefines["FIREBASE_MESSAGING_SENDER_ID"],
            "project_id" to dartDefines["FIREBASE_PROJECT_ID"],
        )
        if (firebase.values.none { it == null }) {
            firebase.forEach { (name, value) -> resValue("string", name, value!!) }
        }
    }

    buildFeatures {
        resValues = true
    }

    // In-app updates: the sideload APK declares REQUEST_INSTALL_PACKAGES so it can open Android's installer for its own
    // update. The Google Play bundle (task bundleRelease) never does; Play updates the app itself.
    val buildingPlayBundle = gradle.startParameter.taskNames.any { it.contains("bundle", ignoreCase = true) }
    sourceSets {
        if (!buildingPlayBundle) {
            getByName("release").manifest.srcFile("src/installer/AndroidManifest.xml")
        }
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(releaseStoreFile!!)
                storePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
            // R8 code and resource shrinking. Keep rules for reflection-based plugins live in proguard-rules.pro.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

dependencies {
    // FileProvider, for handing the downloaded update APK to Android's installer.
    implementation("androidx.core:core:1.13.1")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
