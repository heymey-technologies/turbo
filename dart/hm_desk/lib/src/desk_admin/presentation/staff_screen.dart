import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/desk_kit.dart';
import '../../home/presentation/desk_home.dart';
import '../../sign_in/application/desk_sign_in_controller.dart';
import '../../home/presentation/desk_ui.dart';

/// Desk roles an Admin can give, with the daily work each one does. Admin comes last on purpose.
const staffRoles = <(String, String, String)>[
  (
    'REVIEWER',
    'Reviewer',
    'Checks questions, lessons and past-paper questions against the official source before learners see them.',
  ),
  (
    'CREATOR',
    'Content editor',
    'Writes and edits lessons and questions in Studio. Cannot publish them.',
  ),
  (
    'SUPPORT_AGENT',
    'Support agent',
    'Answers help tickets, looks up a learner, verifies sticker codes at the stall.',
  ),
  (
    'MODERATOR',
    'Moderator',
    'Works reported posts, squad chat and the feed. Applies and lifts sanctions.',
  ),
  (
    'OPS',
    'Ops',
    'Runs exam data: papers, tracks, mocks, Exam Alerts, the stall and challenges.',
  ),
  (
    'FINANCE',
    'Finance',
    'Sees payments, invoices and revenue, and refunds a payment.',
  ),
  (
    'PUBLISHER',
    'Publisher',
    'Edits Expo Challenge questions only. A narrow role for event content.',
  ),
  (
    'INSTITUTION_ADMIN',
    'Institution admin',
    'Runs one institution: its batches, seats and learner progress. Sees nothing else.',
  ),
  (
    'ADMIN',
    'Admin',
    'Everything, including staff, role definitions, switches and the audit log. Give this to as few people as you can.',
  ),
];

/// Quick starts for the people HeyMey actually hires. Each one is just a role with a friendlier name.
const staffPresets = <(String, String)>[
  ('Paper checker', 'REVIEWER'),
  ('Content writer', 'CREATOR'),
  ('Support', 'SUPPORT_AGENT'),
  ('Community moderator', 'MODERATOR'),
  ('Exam data and stall', 'OPS'),
  ('Accounts', 'FINANCE'),
];

String staffRoleLabel(String role) => staffRoles
    .firstWhere((r) => r.$1 == role, orElse: () => (role, role, ''))
    .$2;

final staffListProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final r = await ref.watch(hmApiProvider).listStaff();
      return [
        for (final m in (r['members'] as List? ?? const []))
          if (m is Map<String, dynamic>) m,
      ];
    });

/// Looks an account up by exact email (`POST /v1/desk/admin/staff/lookup`). Overridable in tests.
typedef StaffLookupFn = Future<Map<String, dynamic>> Function(String email);

final staffLookupProvider = Provider<StaffLookupFn>(
  (ref) => ref.read(hmApiProvider).lookupStaffByEmail,
);

/// A plain message for each staff-management failure code the server can send.
String staffErrorMessage(Object e) {
  if (e is! HmApiException) return 'Something went wrong. Please try again.';
  return switch (e.code) {
    'SELF_ROLE_EDIT' => 'You cannot change your own roles. Ask another admin.',
    'REASON_REQUIRED' =>
      'Admin changes need a reason of 10 to 300 characters. Write one and try again.',
    'DESK_REAUTH_REQUIRED' =>
      'For safety, sign in to Desk again, then repeat this. Admin changes need a sign-in from the last 30 minutes.',
    'LAST_ADMIN' => 'This is the last Admin. Give Admin to someone else first.',
    'SELF_LOCKOUT' =>
      'You cannot remove your own Admin role. Ask another admin to do it.',
    'ROLE_NOT_ALLOWED' => 'That account cannot hold this role.',
    'USER_NOT_FOUND' =>
      'No account with this email yet. Ask them to sign up in the app first.',
    _ => e.message,
  };
}

/// Admin Desk: Staff and roles (BOLT-0123). Add someone by email with a role, or take a role away. The person signs
/// in at Desk with that email and sets up an authenticator app the first time. Every change is audited.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  String _message(Object e) => staffErrorMessage(e);

  /// Shows the plain message. A stale Desk sign-in also takes the admin back to Desk sign-in.
  void _fail(WidgetRef ref, HmToastTarget messenger, Object e) {
    messenger.show(_message(e), kind: HmToastKind.error);
    if (e is HmApiException && e.code == 'DESK_REAUTH_REQUIRED') {
      ref.read(deskSignInProvider.notifier).logout();
    }
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref, {
    String? email,
  }) async {
    final added = await showDialog<_Grant>(
      context: context,
      builder: (_) => _AddStaffDialog(email: email),
    );
    if (added == null || !context.mounted) return;
    final messenger = HmToast.of(context);
    try {
      final changed = await ref
          .read(hmApiProvider)
          .grantStaffRole(added.email, added.role, reason: added.reason);
      messenger.success(
        changed
            ? '${added.email} is now ${staffRoleLabel(added.role)}.'
            : '${added.email} already had that role.',
      );
      ref.invalidate(staffListProvider);
    } on Object catch (e) {
      _fail(ref, messenger, e);
    }
  }

  /// Switch a staff member off or on. The server refuses yourself and the last Admin.
  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
  ) async {
    final off = member['disabled'] == true;
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .setStaffEnabled(
            '${member['userId']}',
            off,
            reason: off ? null : 'Switched off in Desk',
          );
      ref.invalidate(staffListProvider);
      messenger.success(
        off ? 'Switched on.' : 'Switched off. Their sessions have ended.',
      );
    } on Object catch (e) {
      _fail(ref, messenger, e);
    }
  }

  /// For a lost or new phone: the person sets up a new authenticator the next time they sign in.
  Future<void> _resetAuthenticator(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
  ) async {
    final email = '${member['email'] ?? 'this person'}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: const Text('Reset authenticator?'),
        content: Text(
          '$email will be signed out of Desk. Next time they sign in with their email code, '
          'they scan a new QR code with their authenticator app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('staff-reset-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .resetStaffAuthenticator('${member['userId']}');
      messenger.success(
        '$email will set up a new authenticator at next sign-in.',
      );
    } on Object catch (e) {
      _fail(ref, messenger, e);
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
    String role,
  ) async {
    final email = '${member['email'] ?? 'this person'}';
    final result = await showDialog<_Removal>(
      context: context,
      builder: (_) => _RemoveDialog(email: email, role: role),
    );
    if (result == null || !context.mounted) return;
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .revokeStaffRole('${member['userId']}', role, reason: result.reason);
      messenger.success('Removed ${staffRoleLabel(role)} from $email.');
      ref.invalidate(staffListProvider);
    } on Object catch (e) {
      _fail(ref, messenger, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffListProvider);
    final viewer = ref.watch(deskViewerIdProvider);
    final list = staff.value ?? const <Map<String, dynamic>>[];
    int holding(String role) => list
        .where(
          (m) => (m['roles'] as List? ?? const []).any(
            (r) => r is Map && r['role'] == role,
          ),
        )
        .length;
    return DeskPage(
      title: 'Staff and roles',
      subtitle:
          'Give each person only the role their work needs, so nobody has to share the Admin account. '
          'Every change is recorded in the audit log.',
      pic: HmPic.meyWink,
      onRefresh: () async => ref.invalidate(staffListProvider),
      actions: [
        DeskButton(
          key: const Key('staff-matrix'),
          label: 'Who can do what',
          icon: Icons.grid_view_rounded,
          primary: false,
          onPressed: () => showDeskRoleMatrix(context),
        ),
        DeskButton(
          key: const Key('staff-add'),
          label: 'Add staff',
          icon: Icons.person_add_alt_1_rounded,
          onPressed: () => _add(context, ref),
        ),
      ],
      stats: [
        DeskStat(
          label: 'Staff',
          value: staff.whenOrNull(data: (m) => '${m.length}') ?? '–',
          icon: Icons.group_outlined,
        ),
        DeskStat(
          label: 'Admins',
          value: staff.hasValue ? '${holding('ADMIN')}' : '–',
          icon: Icons.admin_panel_settings_outlined,
        ),
        DeskStat(
          label: 'Ops',
          value: staff.hasValue ? '${holding('OPS')}' : '–',
          icon: Icons.event_note_outlined,
        ),
      ],
      children: [
        const _OnboardingHint(),
        DeskCard(
          title: 'Team',
          child: staff.when(
            loading: () => const DeskLoading(),
            error: (e, _) => DeskState.error(
              message: _message(e),
              onAction: () => ref.invalidate(staffListProvider),
            ),
            data: (members) => members.isEmpty
                ? const DeskState(message: 'No staff yet.')
                : Column(
                    children: [
                      for (final m in members)
                        Container(
                          key: Key('staff-${m['userId']}'),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: DeskColors.border),
                            ),
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 220,
                                  maxWidth: 360,
                                ),
                                child: Text(
                                  '${m['email'] ?? 'No email'}',
                                  style: const TextStyle(
                                    color: DeskColors.text,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (viewer != null &&
                                      '${m['userId']}' == viewer)
                                    const Chip(
                                      key: Key('staff-self-note'),
                                      label: Text('You'),
                                    ),
                                  for (final r
                                      in (m['roles'] as List? ?? const []))
                                    if (r is Map)
                                      InputChip(
                                        key: Key(
                                          'staff-${m['userId']}-${r['role']}',
                                        ),
                                        label: Text(
                                          staffRoleLabel('${r['role']}'),
                                        ),
                                        onDeleted:
                                            viewer != null &&
                                                '${m['userId']}' == viewer
                                            ? null
                                            : () => _remove(
                                                context,
                                                ref,
                                                m,
                                                '${r['role']}',
                                              ),
                                        deleteButtonTooltipMessage:
                                            'Remove this role',
                                      ),
                                ],
                              ),
                              if (m['disabled'] == true)
                                const Chip(label: Text('Switched off')),
                              if (viewer == null || '${m['userId']}' != viewer)
                                TextButton.icon(
                                  key: Key('staff-${m['userId']}-add-role'),
                                  icon: const Icon(
                                    Icons.add_moderator_outlined,
                                  ),
                                  label: const Text('Add role'),
                                  onPressed: m['email'] == null
                                      ? null
                                      : () => _add(
                                          context,
                                          ref,
                                          email: '${m['email']}',
                                        ),
                                ),
                              TextButton.icon(
                                key: Key('staff-${m['userId']}-toggle'),
                                icon: Icon(
                                  m['disabled'] == true
                                      ? Icons.toggle_off_outlined
                                      : Icons.toggle_on_outlined,
                                ),
                                label: Text(
                                  m['disabled'] == true
                                      ? 'Switch on'
                                      : 'Switch off',
                                ),
                                onPressed: () => _toggle(context, ref, m),
                              ),
                              if (viewer == null || '${m['userId']}' != viewer)
                                TextButton.icon(
                                  key: Key('staff-${m['userId']}-reset-2fa'),
                                  icon: const Icon(
                                    Icons.phonelink_lock_outlined,
                                  ),
                                  label: const Text('Reset authenticator'),
                                  onPressed: () =>
                                      _resetAuthenticator(context, ref, m),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// How a new team member gets in. Shown above the team so nobody tries to add a person who has no account yet.
class _OnboardingHint extends StatelessWidget {
  const _OnboardingHint();

  @override
  Widget build(BuildContext context) => const DeskCard(
    title: 'Adding a new team member',
    child: Column(
      key: Key('staff-hint'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Step(
          '1',
          'They sign up in the HeyMey app with their own email. Desk cannot create an account for them.',
        ),
        _Step('2', 'You add that email here and pick one role.'),
        _Step(
          '3',
          'They open desk.heymey.app, sign in with the emailed code and set up an authenticator app (TOTP) the first time.',
        ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.n, this.text);
  final String n;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: DeskColors.amber,
          child: Text(
            n,
            style: const TextStyle(
              color: Color(0xFF2B1A05),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: DeskColors.text)),
        ),
      ],
    ),
  );
}

/// "Who can do what": built from the live section list, so it can never drift from the sidebar.
Future<void> showDeskRoleMatrix(BuildContext context) => showDialog<void>(
  context: context,
  builder: (c) => HmDialog(
    title: const Text('Who can do what'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          key: const Key('role-matrix'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (id, label, what) in staffRoles) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: DeskColors.amber,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(what, style: const TextStyle(color: DeskColors.muted)),
              const SizedBox(height: 4),
              Text(
                id == 'ADMIN'
                    ? 'Opens every page.'
                    : [
                        for (final s in DeskSection.values)
                          if (s.roles.contains(id)) s.label,
                      ].join(', '),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Every role also opens Home and Notifications. The server checks the role again on every action.',
              style: TextStyle(color: DeskColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Text(
              'Rules for changing roles',
              style: TextStyle(
                color: DeskColors.amber,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Column(
              key: Key('role-rules'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Rule(
                  'Giving or removing Admin needs a written reason of 10 to 300 characters. It is saved in the audit log.',
                ),
                _Rule(
                  'Giving or removing Admin, and resetting an authenticator, need a Desk sign-in from the last 30 minutes. If it is older, sign in again.',
                ),
                _Rule(
                  'You cannot change your own roles or reset your own authenticator. Ask another admin.',
                ),
                _Rule(
                  'The person must already have an account, and it must be an 18+ account.',
                ),
                _Rule(
                  'Ops cannot show a learner\'s full email address. Only Support and Admin can.',
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
    ],
  ),
);

class _Rule extends StatelessWidget {
  const _Rule(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(color: DeskColors.muted)),
        Expanded(
          child: Text(text, style: const TextStyle(color: DeskColors.text)),
        ),
      ],
    ),
  );
}

/// Why ADMIN is given or taken: 10 to 300 characters, kept in the audit log.
bool _reasonOk(String s) => s.trim().length >= 10 && s.trim().length <= 300;

class _Grant {
  const _Grant(this.email, this.role, this.reason);
  final String email;
  final String role;
  final String? reason;
}

class _Removal {
  const _Removal(this.reason);
  final String? reason;
}

class _RemoveDialog extends StatefulWidget {
  const _RemoveDialog({required this.email, required this.role});
  final String email;
  final String role;

  @override
  State<_RemoveDialog> createState() => _RemoveDialogState();
}

class _RemoveDialogState extends State<_RemoveDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _isAdmin => widget.role == 'ADMIN';

  @override
  Widget build(BuildContext context) {
    final label = staffRoleLabel(widget.role);
    final text = _reason.text;
    return HmDialog(
      title: Text('Remove $label?'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.email} will lose $label access at once.'),
            if (_isAdmin) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('staff-remove-reason'),
                controller: _reason,
                maxLength: 300,
                minLines: 2,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Reason (kept in the audit log)',
                  errorText: text.isNotEmpty && !_reasonOk(text)
                      ? 'Write at least 10 characters.'
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('staff-remove-confirm'),
          onPressed: _isAdmin && !_reasonOk(text)
              ? null
              : () => Navigator.pop(
                  context,
                  _Removal(_isAdmin ? text.trim() : null),
                ),
          child: const Text('Remove'),
        ),
      ],
    );
  }
}

class _AddStaffDialog extends ConsumerStatefulWidget {
  const _AddStaffDialog({this.email});

  /// Set when adding a role to someone already on the team: the email is fixed.
  final String? email;

  @override
  ConsumerState<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends ConsumerState<_AddStaffDialog> {
  late final _email = TextEditingController(text: widget.email ?? '');
  final _reason = TextEditingController();
  String? _role;
  bool _adminOk = false;
  String? _error;

  /// The result of the email lookup: null until checked, reset whenever the email changes.
  Map<String, dynamic>? _account;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (widget.email != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _reason.dispose();
    super.dispose();
  }

  String get _clean => _email.text.trim().toLowerCase();

  bool get _canHold =>
      _account?['found'] == true && _account?['canHoldStaffRole'] == true;

  bool get _ready =>
      _canHold &&
      _role != null &&
      (_role != 'ADMIN' || (_adminOk && _reasonOk(_reason.text)));

  Future<void> _check() async {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_clean)) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _error = null;
      _checking = true;
    });
    try {
      final r = await ref.read(staffLookupProvider)(_clean);
      if (mounted) setState(() => _account = r);
    } on Object catch (e) {
      if (mounted) setState(() => _error = staffErrorMessage(e));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Widget _accountNote() {
    final a = _account;
    if (a == null) return const SizedBox.shrink();
    if (a['found'] != true) {
      return const _Note(
        'No account with this email yet. Ask them to sign up in the app first.',
        warn: true,
      );
    }
    if (a['canHoldStaffRole'] != true) {
      return const _Note(
        'Under-18 accounts cannot hold staff roles',
        warn: true,
      );
    }
    final held = [
      for (final r in (a['roles'] as List? ?? const []))
        if (deskRoleLabels.containsKey('$r')) deskRoleLabels['$r']!,
    ];
    return _Note(
      held.isEmpty
          ? 'Account found. No Desk roles yet.'
          : 'Account found. Current roles: ${held.join(', ')}.',
      key: const Key('staff-current-roles'),
    );
  }

  void _submit() {
    if (!_ready) return;
    Navigator.pop(
      context,
      _Grant(_clean, _role!, _role == 'ADMIN' ? _reason.text.trim() : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmDialog(
      title: Text(widget.email == null ? 'Add staff' : 'Add a role'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('staff-email'),
                controller: _email,
                readOnly: widget.email != null,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  helperText: widget.email == null
                      ? 'They must have signed up in the app first.'
                      : null,
                  errorText: _error,
                ),
                onChanged: (_) => setState(() {
                  _account = null;
                  _error = null;
                }),
                onSubmitted: (_) => _check(),
              ),
              if (widget.email == null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const Key('staff-lookup'),
                    onPressed: _checking ? null : _check,
                    icon: const Icon(Icons.search_rounded),
                    label: Text(_checking ? 'Checking...' : 'Check email'),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _accountNote(),
              const SizedBox(height: 16),
              Text('Quick start', style: text.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, role) in staffPresets)
                    ChoiceChip(
                      key: Key('staff-preset-$role'),
                      label: Text(label),
                      selected: _role == role,
                      onSelected: (_) => setState(() {
                        _role = role;
                        _adminOk = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Role', style: text.titleSmall),
              RadioGroup<String>(
                groupValue: _role,
                onChanged: (v) => setState(() {
                  _role = v;
                  _adminOk = false;
                }),
                child: Column(
                  children: [
                    for (final (id, label, what) in staffRoles)
                      RadioListTile<String>(
                        key: Key('staff-role-$id'),
                        value: id,
                        contentPadding: EdgeInsets.zero,
                        title: Text(label),
                        subtitle: Text(what),
                      ),
                  ],
                ),
              ),
              if (_role == 'ADMIN')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Material(
                    key: const Key('staff-admin-warning'),
                    color: DeskColors.danger.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(HmRadius.md),
                      side: const BorderSide(color: DeskColors.danger),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Admin can change staff, roles, switches, prices and read every audit entry. '
                            'Most team members need a smaller role.',
                            style: TextStyle(color: DeskColors.text),
                          ),
                          CheckboxListTile(
                            key: const Key('staff-admin-confirm'),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _adminOk,
                            onChanged: (v) =>
                                setState(() => _adminOk = v ?? false),
                            title: const Text(
                              'I understand and want to give Admin',
                            ),
                          ),
                          TextField(
                            key: const Key('staff-admin-reason'),
                            controller: _reason,
                            maxLength: 300,
                            minLines: 2,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: 'Reason (kept in the audit log)',
                              errorText:
                                  _reason.text.isNotEmpty &&
                                      !_reasonOk(_reason.text)
                                  ? 'Write at least 10 characters.'
                                  : null,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('staff-add-confirm'),
          onPressed: _ready ? _submit : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key, this.warn = false});
  final String text;
  final bool warn;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: warn ? DeskColors.danger : DeskColors.muted,
      fontWeight: FontWeight.w700,
    ),
  );
}
