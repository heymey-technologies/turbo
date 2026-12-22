import 'package:material_ui/material_ui.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../domain/age_gate.dart';
import '../domain/profile_draft.dart';
import 'dob_step.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// The server's PROFILE_REQUIRED code: an account with no saved date of birth asked for something that needs the
/// 18+ check (posting, search, payments, invites, rankings, new groups).
const profileRequiredCode = 'PROFILE_REQUIRED';

/// Shown when the server refuses with PROFILE_REQUIRED and the user has no 18+ answer yet.
const guardianPathMessage =
    'HeyMey accounts are for 18 and over. If you are 13 to 17, a parent or guardian has to approve your account '
    'first. Sign out, start again and enter your real date of birth, and we will help you ask them.';

/// Opens [ProfileRequiredSheet]. Returns true when the date of birth was saved.
Future<bool> showProfileRequiredSheet(
  BuildContext context, {
  required Future<void> Function(ProfileAnswersInput answers) save,
  required DateTime now,
  VoidCallback? onSignOut,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        ProfileRequiredSheet(save: save, now: now, onSignOut: onSignOut),
  );
  return saved ?? false;
}

/// Asks for the date of birth (and the highest qualification, which the profile needs) and saves it through
/// `PUT /v1/me/profile`. The server runs the 18+ check; under 18 it answers UNDER_18 and stores nothing.
class ProfileRequiredSheet extends StatefulWidget {
  const ProfileRequiredSheet({
    super.key,
    required this.save,
    required this.now,
    this.onSignOut,
  });

  final Future<void> Function(ProfileAnswersInput answers) save;
  final DateTime now;
  final VoidCallback? onSignOut;

  @override
  State<ProfileRequiredSheet> createState() => _ProfileRequiredSheetState();
}

class _ProfileRequiredSheetState extends State<ProfileRequiredSheet> {
  int? _day;
  int? _month;
  int? _year;
  QualificationChoice? _qualification;
  String? _error;
  bool _under18 = false;
  bool _busy = false;

  bool get _ready =>
      _day != null && _month != null && _year != null && _qualification != null;

  Future<void> _submit() async {
    if (!_ready || _busy) return;
    if (!AgeGate.isRealDate(_year!, _month!, _day!)) {
      setState(() => _error = 'Please pick a real date.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.save(
        ProfileAnswersInput(
          dateOfBirth: DateTime(_year!, _month!, _day!),
          qualification: _qualification!.wire,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on HmApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (e.code == 'UNDER_18') {
          _under18 = true;
        } else {
          _error = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final thisYear = AgeGate.istToday(widget.now).year;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          HmSpace.xl,
          0,
          HmSpace.xl,
          HmSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _under18
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      guardianPathMessage,
                      key: const Key('profile-required-under-18'),
                      style: text.titleMedium,
                    ),
                  ),
                  const SizedBox(height: HmSpace.xl),
                  if (widget.onSignOut != null) ...[
                    HmPrimaryButton(
                      key: const Key('profile-required-sign-out'),
                      label: 'Sign out',
                      onPressed: widget.onSignOut,
                    ),
                    const SizedBox(height: HmSpace.sm),
                  ],
                  HmSecondaryButton(
                    label: 'Close',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Add your date of birth', style: text.titleLarge),
                  const SizedBox(height: HmSpace.sm),
                  Text(
                    'Add your date of birth to unlock this. Posting, search, payments, invites, rankings and new '
                    'groups open once we know you are 18 or over. Studying stays open either way.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: HmSpace.lg),
                  Wrap(
                    spacing: HmSpace.md,
                    runSpacing: HmSpace.md,
                    children: [
                      DobPartPicker(
                        key: const Key('profile-dob-day'),
                        label: 'Day',
                        width: 96,
                        value: _day,
                        items: {for (var d = 1; d <= 31; d++) d: '$d'},
                        onChanged: (v) => setState(() {
                          _day = v;
                          _error = null;
                        }),
                      ),
                      DobPartPicker(
                        key: const Key('profile-dob-month'),
                        label: 'Month',
                        width: 160,
                        value: _month,
                        items: {
                          for (var m = 1; m <= 12; m++) m: _months[m - 1],
                        },
                        onChanged: (v) => setState(() {
                          _month = v;
                          _error = null;
                        }),
                      ),
                      DobPartPicker(
                        key: const Key('profile-dob-year'),
                        label: 'Year',
                        width: 120,
                        value: _year,
                        items: {
                          for (var y = thisYear; y >= thisYear - 80; y--)
                            y: '$y',
                        },
                        onChanged: (v) => setState(() {
                          _year = v;
                          _error = null;
                        }),
                      ),
                      DobPartPicker(
                        key: const Key('profile-qualification'),
                        label: 'Highest qualification',
                        width: 240,
                        value: _qualification?.index,
                        items: {
                          for (final q in QualificationChoice.values)
                            q.index: q.label,
                        },
                        onChanged: (v) => setState(() {
                          _qualification = v == null
                              ? null
                              : QualificationChoice.values[v];
                          _error = null;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: HmSpace.md),
                  Text(
                    'We use it to check the 18+ rule and exam age limits.',
                    style: text.bodySmall,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: HmSpace.md),
                    Text(
                      _error!,
                      key: const Key('profile-required-error'),
                      style: text.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: HmSpace.xl),
                  HmPrimaryButton(
                    key: const Key('profile-required-save'),
                    label: _busy ? 'Saving' : 'Save',
                    onPressed: _ready && !_busy ? _submit : null,
                  ),
                ],
              ),
      ),
    );
  }
}
