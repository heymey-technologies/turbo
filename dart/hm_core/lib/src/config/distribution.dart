import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where this Android build is installed from, set at build time with `--dart-define=DISTRIBUTION=play|sideload`
/// (docs/playstore/README.md). The sideload APK from dl.heymey.app updates itself through the in-app download
/// prompt and pays with Razorpay. The Google Play build must not download or install APKs (Play's Device and Network
/// Abuse policy), so it updates through Play In-App Updates and sells digital goods through Play Billing.
enum Distribution { sideload, play }

Distribution distributionFrom(String value) =>
    value == 'play' ? Distribution.play : Distribution.sideload;

final distributionProvider = Provider<Distribution>(
  (ref) => distributionFrom(const String.fromEnvironment('DISTRIBUTION')),
);

/// Founder switch for Play Billing in the Play build (`--dart-define=PLAY_BILLING=true`). Off by default: until the
/// billing decision in docs/playstore/billing.md is made, the Play build sells nothing and says so.
final playBillingEnabledProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('PLAY_BILLING'),
);
