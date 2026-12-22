import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';

/// "Share with mates" (plan v2 Phase 4): posts a real study moment to the feed, only when the learner taps it.
/// kind: study_log | milestone | mock_score. The body is built from the learner's own result, never invented.
class ShareWithMatesButton extends ConsumerStatefulWidget {
  const ShareWithMatesButton({
    super.key,
    required this.kind,
    required this.body,
  });

  final String kind;
  final String body;

  @override
  ConsumerState<ShareWithMatesButton> createState() =>
      _ShareWithMatesButtonState();
}

class _ShareWithMatesButtonState extends ConsumerState<ShareWithMatesButton> {
  bool _busy = false;
  bool _done = false;

  Future<void> _share() async {
    if (_busy || _done) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    var msg = 'Shared to your mates';
    try {
      final body = widget.body.length > 280
          ? widget.body.substring(0, 280)
          : widget.body;
      await ref.read(hmApiProvider).sharePost(widget.kind, body);
      _done = true;
    } on Object catch (e) {
      msg = messageOf(e);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.show(msg);
  }

  @override
  Widget build(BuildContext context) => HmGhostButton(
    key: const Key('share-with-mates'),
    label: _done ? 'Shared' : 'Share with mates',
    icon: _done ? Icons.check_rounded : Icons.campaign_outlined,
    onPressed: _busy || _done ? null : _share,
  );
}
