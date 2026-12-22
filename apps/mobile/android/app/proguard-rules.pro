# R8 keep rules for the release build. Flutter adds its own engine rules; these cover plugins that use reflection
# or JNI and do not ship consumer rules.

# Razorpay Checkout (https://razorpay.com/docs/payments/payment-gateway/android-integration/standard/build-integration/#proguard-rules)
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** { *; }
-optimizations !method/inlining/
-keepclasseswithmembers class * {
  public void onPayment*(...);
}

# flutter_webrtc: native code calls into these classes by name.
-keep class org.webrtc.** { *; }
-dontwarn org.webrtc.**

# Flutter's deferred-components hooks reference Play Core classes the app does not bundle.
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Google Play Billing (in_app_purchase) ships consumer rules; this keeps AIDL stubs on older R8 versions.
-keep class com.android.vending.billing.** { *; }

# Our own platform channels (focus blocking, secure screens) are called from Dart by method name, not reflection,
# but the foreground service is referenced from the manifest.
-keep class app.heymey.heymey_mobile.FocusGuardService { *; }

# Credential Manager (passkeys, Google sign-in): the Play services provider is found by reflection.
-if class androidx.credentials.CredentialManager
-keep class androidx.credentials.playservices.** { *; }
