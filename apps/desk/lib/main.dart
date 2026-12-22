import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

/// Desk's version name. Desk is a web app: it never gets an update prompt, only the server's APP_UPDATE_REQUIRED.
const appVersion = '0.1.0';

/// HeyMey Desk (web). Staff only; aspirants are refused by the server (blueprint §15).
/// Desk sessions are short and kept in memory first, backed by secure storage.
void main() {
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        apiConfigProvider.overrideWithValue(
          ApiConfig.fromEnvironment(appVersion: appVersion),
        ),
        tokenStoreProvider.overrideWith(
          (ref) => CachedTokenStore(
            SecureTokenStore(
              ref.watch(secureKeyValueProvider),
              key: 'hm.desk.tokens',
            ),
          ),
        ),
      ],
      child: const HeyMeyDesk(),
    ),
  );
}

final deskRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const DeskSignInFlow()),
    // Emailed set-up link: /invite#<token>. The token stays in the fragment, out of server logs.
    GoRoute(
      path: '/invite',
      builder: (context, _) => InviteAcceptScreen(
        token: Uri.base.fragment,
        onDone: () => context.go('/'),
      ),
    ),
  ],
);

class HeyMeyDesk extends ConsumerWidget {
  const HeyMeyDesk({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateRequired = ref.watch(updateRequiredProvider);
    return MaterialApp.router(
      title: 'HeyMey Desk',
      theme: HmTheme.light(),
      darkTheme: HmTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: deskRouter,
      builder: (context, child) => updateRequired
          ? const Scaffold(
              body: HmErrorView(message: 'Please update HeyMey to continue.'),
            )
          : child!,
    );
  }
}
