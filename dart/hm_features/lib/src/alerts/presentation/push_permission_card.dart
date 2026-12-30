import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../engage/application/device_notifications.dart';
import '../application/push_registration.dart';

/// Alert settings, first card: this phone does not show HeyMey's notifications yet, so the switches below would
/// only fill the in-app inbox. The learner opened this screen for alerts, which is the moment to ask. Takes no space
/// when notifications are allowed, or when this build cannot receive pushes.
class PushPermissionCard extends ConsumerStatefulWidget {
  const PushPermissionCard({super.key});

  @override
  ConsumerState<PushPermissionCard> createState() => _PushPermissionCardState();
}

class _PushPermissionCardState extends ConsumerState<PushPermissionCard> {
  NotifyPermission? _permission;
  var _busy = false;
  AppLifecycleListener? _life;

  @override
  void initState() {
    super.initState();
    if (!ref.read(pushTokenSourceProvider).available) return;
    // Back from the phone's settings: the answer may have changed there.
    _life = AppLifecycleListener(onResume: () => unawaited(_check()));
    unawaited(_check());
  }

  @override
  void dispose() {
    _life?.dispose();
    super.dispose();
  }

  Future<void> _check() async =>
      _set(await ref.read(deviceNotificationsProvider).permission());

  void _set(NotifyPermission next) {
    if (!mounted) return;
    final before = _permission;
    setState(() => _permission = next);
    if (next == NotifyPermission.granted &&
        before != null &&
        before != NotifyPermission.granted) {
      unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
    }
  }

  Future<void> _act() async {
    final device = ref.read(deviceNotificationsProvider);
    if (_permission == NotifyPermission.denied) {
      await device.openSettings();
      return;
    }
    setState(() => _busy = true);
    final next = await device.request();
    _set(next);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final denied = _permission == NotifyPermission.denied;
    if (!denied && _permission != NotifyPermission.prompt) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: HmCard(
        key: const Key('alerts-permission'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Notifications are off on this phone',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              denied
                  ? 'Allow notifications for HeyMey in your phone settings to get exam news when the app is closed.'
                  : 'Allow them to get exam news when the app is closed. Your choices below still apply.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: HmSpace.md),
            HmPrimaryButton(
              key: const Key('alerts-permission-act'),
              label: denied ? 'Open phone settings' : 'Turn on notifications',
              onPressed: _busy ? null : _act,
            ),
          ],
        ),
      ),
    );
  }
}
