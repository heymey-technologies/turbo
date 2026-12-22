import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';

void main() {
  test('only the Play Store package counts as Google Play', () {
    expect(isPlayInstaller('com.android.vending'), isTrue);
    expect(isPlayInstaller(null), isFalse);
    expect(isPlayInstaller('com.android.packageinstaller'), isFalse);
  });

  test('a failing channel reads as unknown', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      await readInstallerPackage(channel: const MethodChannel('missing')),
      isNull,
    );
  });

  ProviderContainer container(Distribution d, String? installer) {
    final c = ProviderContainer(
      overrides: [
        distributionProvider.overrideWithValue(d),
        installerPackageProvider.overrideWith((ref) async => installer),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('sideload build installed from Play updates on Google Play', () async {
    final c = container(Distribution.sideload, 'com.android.vending');
    await c.read(installerPackageProvider.future);
    expect(c.read(updateViaPlayProvider), isTrue);
  });

  test('sideload build from the browser keeps the APK update', () async {
    final c = container(Distribution.sideload, null);
    await c.read(installerPackageProvider.future);
    expect(c.read(updateViaPlayProvider), isFalse);
  });

  test('the Play build always updates on Google Play', () {
    expect(
      container(Distribution.play, null).read(updateViaPlayProvider),
      isTrue,
    );
  });
}
