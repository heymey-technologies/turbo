import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';

/// Staff tools live in Desk, which needs two-step sign-in. The learner app only points staff there and never
/// carries Desk powers itself.
const deskUrl = 'https://desk.heymey.app';

class StaffQuickActionsScreen extends ConsumerWidget {
  const StaffQuickActionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HmScreen(
      title: 'Staff tools',
      body: HmEmptyView(
        key: const Key('staff-quick-actions'),
        title: 'Staff work happens in Desk',
        message:
            'Review, moderation, support and the emergency switch are in Desk, behind two-step sign-in. '
            'Open it in your browser.',
        actionLabel: 'Open Desk',
        onAction: () async {
          final toast = HmToast.of(context);
          final ok = await ref.read(linkOpenerProvider).open(deskUrl);
          if (!ok) {
            toast.show(
              'Could not open the browser. Go to $deskUrl.',
              kind: HmToastKind.error,
            );
          }
        },
      ),
    );
  }
}
