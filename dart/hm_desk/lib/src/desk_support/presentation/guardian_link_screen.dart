// Support Desk: guardian link of an under-18 account (plan v2 Phase 7). Shows only the link state, never the
// guardian's email or name. Revoking closes the child's account and is audited with the reason.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class GuardianLinkScreen extends ConsumerStatefulWidget {
  const GuardianLinkScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  ConsumerState<GuardianLinkScreen> createState() => _GuardianLinkScreenState();
}

class _GuardianLinkScreenState extends ConsumerState<GuardianLinkScreen> {
  final _childId = TextEditingController();
  final _reason = TextEditingController();
  Map<String, dynamic>? _link;
  String? _error;
  bool _busy = false;

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  void dispose() {
    _childId.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final id = _childId.text.trim();
    if (!_uuid.hasMatch(id)) {
      setState(() => _error = 'Paste the child account id (a UUID).');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final l = await ref.read(hmApiProvider).deskGuardianLink(id);
      if (mounted) setState(() => _link = l);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _revoke() async {
    final id = _childId.text.trim();
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => HmDialog(
        title: const Text('Revoke this link?'),
        content: const Text(
          'The child account is closed now and scheduled for deletion after 7 days. This is recorded in the audit log with your reason.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('guardian-revoke-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final l = await ref
          .read(hmApiProvider)
          .deskGuardianRevoke(id, _reason.text.trim());
      if (mounted) setState(() => _link = l);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _link;
    final status = l == null ? null : '${l['status']}';
    return DeskPage(
      title: 'Guardian links',
      subtitle:
          'See whether a parent or guardian approved an under-18 account, and revoke on their request.',
      pic: HmPic.meyThumbs,
      actions: [
        DeskButton(
          label: 'Back to inbox',
          primary: false,
          onPressed: widget.onBack,
        ),
      ],
      children: [
        DeskCard(
          child: Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('guardian-desk-child'),
                  controller: _childId,
                  decoration: const InputDecoration(
                    labelText: 'Child account id',
                  ),
                ),
                const SizedBox(height: 12),
                DeskButton(
                  key: const Key('guardian-desk-lookup'),
                  label: 'Look up',
                  busy: _busy,
                  onPressed: _lookup,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      key: const Key('guardian-desk-error'),
                      style: const TextStyle(color: DeskColors.danger),
                    ),
                  ),
                if (l != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    status == 'none'
                        ? 'No guardian link for this account.'
                        : status == 'approved'
                        ? 'Approved'
                              '${l['pausedAt'] != null ? ' (paused)' : ''}'
                              ', consent notice ${l['consentVersion']}'
                        : 'Revoked by ${l['revokedBy']} on ${l['revokedAt']}',
                    key: const Key('guardian-desk-status'),
                  ),
                  if (status == 'approved') ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('guardian-desk-reason'),
                      controller: _reason,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Reason (at least 10 characters)',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    DeskButton(
                      key: const Key('guardian-desk-revoke'),
                      label: 'Revoke link',
                      busy: _busy,
                      onPressed: _reason.text.trim().length < 10
                          ? null
                          : _revoke,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
