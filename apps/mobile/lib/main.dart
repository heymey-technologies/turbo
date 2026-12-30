import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'src/diagnostics/sentry_reporter.dart';
import 'src/push/firebase_push.dart';
import 'src/push/push_host.dart';
import 'src/reader/pdfrx_surface.dart';
import 'src/router.dart';

/// Fallback version name for local builds. CI passes the real name and build number (`--dart-define=APP_VERSION`,
/// `APP_BUILD`) from pubspec.yaml and tools/release/version-code.mjs; update checks compare the build number.
const appVersion = '0.1.0';

/// HeyMey mobile app. Composition root only: screens come from hm_features. Never depends on hm_desk.
void main() {
  ErrorReporting.runGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    // Errors nobody caught go to ErrorReporting.reporter: a log, or Sentry when the build carries SENTRY_DSN.
    ErrorReporting.install();
    startCrashReporting();
    // One object for the life of the app: UserScope rebuilds every provider when the learner signs out.
    final push = pushTokenSourceFromEnvironment();
    runApp(
      UserScope(
        overrides: [
          apiConfigProvider.overrideWithValue(
            ApiConfig.fromEnvironment(appVersion: appVersion),
          ),
          // Features open routes through the app router (release 2.3), so a step picked in a sheet still
          // opens after the screen under it has closed.
          routeOpenerProvider.overrideWith(
            (ref) =>
                (_, route) => ref.read(routerProvider).push(route),
          ),
          goTodayProvider.overrideWith(
            (ref) =>
                (_) => ref.read(routerProvider).go('/today'),
          ),
          pushTokenSourceProvider.overrideWithValue(push),
          // The in-app PDF reader draws pages with pdfrx (MIT, pdfium).
          readerSurfaceProvider.overrideWithValue(pdfrxSurface),
          liteModeProvider.overrideWith(
            (ref) => ref.watch(sessionProvider) == SessionStatus.signedIn
                ? ref.watch(
                    meProvider.select((m) => m.value?.liteMode ?? false),
                  )
                : false,
          ),
        ],
        child: const HeyMeyApp(),
      ),
    );
  });
}

class HeyMeyApp extends ConsumerWidget {
  const HeyMeyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A theme cosmetic tints the page; only when signed in, so the catalogue is never fetched before an account.
    final tint = ref.watch(sessionProvider) == SessionStatus.signedIn
        ? ref.watch(myThemeTintProvider)
        : null;
    return MaterialApp.router(
      title: 'HeyMey',
      theme: tint == null
          ? HmTheme.light()
          : HmTheme.fromPalette(HmPalette.light.tinted(tint)),
      darkTheme: tint == null
          ? HmTheme.dark()
          : HmTheme.fromPalette(HmPalette.dark.tinted(tint)),
      // Warm light by default (BOLT-0117); the learner can pick dark or "follow the phone" in Settings.
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // Calm Mode (§10.7) and Lite Mode (§10.8) switch off celebrations and decorative motion.
      builder: (context, child) => HmModes(
        calm: ref.watch(meProvider.select((m) => m.value?.calmMode ?? false)),
        lite: ref.watch(liteModeProvider),
        child: HmToaster(
          // Soft and hard updates, and the server's APP_UPDATE_REQUIRED answer (app_update.dart).
          child: PushHost(
            child: UpdateGate(navigatorKey: rootNavigatorKey, child: child!),
          ),
        ),
      ),
    );
  }
}
