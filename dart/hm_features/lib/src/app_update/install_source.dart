import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// Package name of Google Play's store app, as Android reports it for an app installed from Play.
const playStorePackage = 'com.android.vending';

/// True when [installer] (the package Android recorded as the installer) is Google Play.
bool isPlayInstaller(String? installer) => installer == playStorePackage;

/// Asks Android who installed this app. Null when it cannot tell (not Android, a test device, any failure).
Future<String?> readInstallerPackage({MethodChannel? channel}) async {
  try {
    return await (channel ?? const MethodChannel('app.heymey/installer'))
        .invokeMethod<String>('installSource');
  } on Object {
    return null;
  }
}

/// Overridden in tests. The real reader asks the Android side over the installer channel.
final installerPackageProvider = FutureProvider<String?>(
  (ref) => readInstallerPackage(),
);

/// True when updates should go through Google Play: a Play build, or any build Android says Play installed.
/// While the answer is loading it is false, so a sideload phone never flashes the Play wording.
final updateViaPlayProvider = Provider<bool>((ref) {
  if (ref.watch(distributionProvider) == Distribution.play) return true;
  return isPlayInstaller(ref.watch(installerPackageProvider).value);
});
