// Challenges (r22): management runs seasonal challenges for any event, venue or season. Settings, publish, archive and
// live counts live here; questions are written in "Challenge questions" under the challenge's set name.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final deskChallengesProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskChallenges(),
);

String _err(Object e) => e is HmApiException
    ? (e.statusCode == 403
          ? 'Your role does not include this. Ask an Admin if you need it.'
          : e.message)
    : 'Something went wrong. Please try again.';

const _phaseLabels = {
  'draft': 'Draft',
  'scheduled': 'Scheduled',
  'running': 'Running now',
  'ended': 'Ended',
  'archived': 'Archived',
};

class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  Future<void> _form(
    BuildContext context,
    WidgetRef ref, [
    Map<String, dynamic>? c,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ChallengeForm(existing: c),
    );
    if (saved == true) ref.invalidate(deskChallengesProvider);
  }

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    Future<Object?> Function() run,
  ) async {
    final messenger = HmToast.of(context);
    try {
      await run();
      ref.invalidate(deskChallengesProvider);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskChallengesProvider);
    final items = [
      for (final i in (data.value?['items'] as List? ?? const []))
        if (i is Map) i.cast<String, dynamic>(),
    ];
    final api = ref.read(hmApiProvider);
    return DeskPage(
      title: 'Challenges',
      subtitle:
          'Challenges for any season, event or venue. Learners take the one that is live and inside its dates. Each has its own pass mark, time limit, anti-cheat settings and redeem-code prefix.',
      pic: HmPic.expoStall,
      onRefresh: () async => ref.invalidate(deskChallengesProvider),
      actions: [
        DeskButton(
          key: const Key('challenge-new'),
          label: 'New challenge',
          icon: Icons.add_rounded,
          onPressed: () => unawaited(_form(context, ref)),
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskChallengesProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskCard(
                  child: DeskState(
                    message:
                        'No challenges yet. Create one, add its questions, then publish it.',
                  ),
                )
              : DeskGrid(
                  minWidth: 420,
                  children: [
                    for (final c in items)
                      DeskCard(
                        key: Key('challenge-${c['slug']}'),
                        title: '${c['name']}',
                        subtitle:
                            '${c['venueTag']} · ${deskIst('${c['startsAt']}')} to ${deskIst('${c['endsAt']}')}',
                        trailing: DeskChip(
                          _phaseLabels['${c['phase']}'] ?? '${c['phase']}',
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 20,
                              runSpacing: 6,
                              children: [
                                _Fig('Started', '${c['started']}'),
                                _Fig('Submitted', '${c['submitted']}'),
                                _Fig('Passed', '${c['passed']}'),
                                _Fig('Codes', '${c['codesIssued']}'),
                                _Fig('Redeemed', '${c['codesRedeemed']}'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Pass mark ${c['passPercent']}% · ${c['questionCount']} questions in ${c['timeLimitSeconds']} s · leaving the app allowed ${c['maxLeaves']}× · screenshots ${c['blockScreenshots'] == true ? 'blocked' : 'allowed'} · codes start ${c['codePrefix']}-',
                              style: const TextStyle(color: DeskColors.muted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c['activeQuestions']} active questions in set ${c['setName']}',
                              style: const TextStyle(color: DeskColors.muted),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (c['status'] != 'archived')
                                  DeskButton(
                                    label: 'Edit',
                                    primary: false,
                                    onPressed: () =>
                                        unawaited(_form(context, ref, c)),
                                  ),
                                if (c['status'] == 'draft')
                                  DeskButton(
                                    key: Key('publish-${c['slug']}'),
                                    label: 'Publish',
                                    onPressed: () => unawaited(
                                      _act(
                                        context,
                                        ref,
                                        () => api.publishDeskChallenge(
                                          '${c['id']}',
                                        ),
                                      ),
                                    ),
                                  ),
                                if (c['status'] != 'archived')
                                  DeskButton(
                                    key: Key('archive-${c['slug']}'),
                                    label: 'Archive',
                                    primary: false,
                                    onPressed: () => unawaited(
                                      _act(
                                        context,
                                        ref,
                                        () => api.archiveDeskChallenge(
                                          '${c['id']}',
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Fig extends StatelessWidget {
  const _Fig(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: DeskColors.text,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: DeskColors.muted, fontSize: 12),
      ),
    ],
  );
}

class _ChallengeForm extends ConsumerStatefulWidget {
  const _ChallengeForm({this.existing});
  final Map<String, dynamic>? existing;
  @override
  ConsumerState<_ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends ConsumerState<_ChallengeForm> {
  late final _name = TextEditingController(
    text: '${widget.existing?['name'] ?? ''}',
  );
  late final _venue = TextEditingController(
    text: '${widget.existing?['venueTag'] ?? ''}',
  );
  late final _prefix = TextEditingController(
    text: '${widget.existing?['codePrefix'] ?? ''}',
  );
  late final _pass = TextEditingController(
    text: '${widget.existing?['passPercent'] ?? 60}',
  );
  late final _count = TextEditingController(
    text: '${widget.existing?['questionCount'] ?? 10}',
  );
  late final _time = TextEditingController(
    text: '${widget.existing?['timeLimitSeconds'] ?? 200}',
  );
  late final _leaves = TextEditingController(
    text: '${widget.existing?['maxLeaves'] ?? 1}',
  );
  late DateTime _start =
      DateTime.tryParse('${widget.existing?['startsAt']}')?.toLocal() ??
      DateTime.now();
  late DateTime _end =
      DateTime.tryParse('${widget.existing?['endsAt']}')?.toLocal() ??
      DateTime.now().add(const Duration(days: 3));
  late bool _block = widget.existing?['blockScreenshots'] as bool? ?? true;
  String? _error;
  bool _busy = false;

  Future<void> _pick(bool start) async {
    final d = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2026),
      lastDate: DateTime(2035),
    );
    if (d == null) return;
    setState(
      () => start
          ? _start = DateTime(d.year, d.month, d.day, 9)
          : _end = DateTime(d.year, d.month, d.day, 20),
    );
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final body = <String, dynamic>{
      'name': _name.text.trim(),
      'venueTag': _venue.text.trim(),
      'startsAt': _start.toUtc().toIso8601String(),
      'endsAt': _end.toUtc().toIso8601String(),
      'passPercent': int.tryParse(_pass.text.trim()) ?? 0,
      'questionCount': int.tryParse(_count.text.trim()) ?? 0,
      'timeLimitSeconds': int.tryParse(_time.text.trim()) ?? 0,
      'blockScreenshots': _block,
      'maxLeaves': int.tryParse(_leaves.text.trim()) ?? 0,
      'codePrefix': _prefix.text.trim().toUpperCase(),
    };
    try {
      final api = ref.read(hmApiProvider);
      if (widget.existing == null) {
        await api.createDeskChallenge(body);
      } else {
        await api.updateDeskChallenge('${widget.existing!['id']}', body);
      }
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _err(e);
        });
      }
    }
  }

  Widget _f(
    String label,
    TextEditingController c, {
    Key? key,
    bool number = false,
    String? hint,
  }) => TextField(
    key: key,
    controller: c,
    keyboardType: number ? TextInputType.number : null,
    decoration: InputDecoration(labelText: label, helperText: hint),
  );

  @override
  Widget build(BuildContext context) {
    final live = widget.existing?['status'] == 'live';
    return HmDialog(
      title: Text(widget.existing == null ? 'New challenge' : 'Edit challenge'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _f('Name', _name, key: const Key('challenge-name')),
              _f(
                'Venue or event tag',
                _venue,
                key: const Key('challenge-venue'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => unawaited(_pick(true)),
                      child: Text(
                        'Starts ${_start.toIso8601String().substring(0, 10)}',
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => unawaited(_pick(false)),
                      child: Text(
                        'Ends ${_end.toIso8601String().substring(0, 10)}',
                      ),
                    ),
                  ),
                ],
              ),
              _f('Pass mark (%)', _pass, number: true),
              _f('Questions per attempt', _count, number: true),
              _f('Time limit (seconds)', _time, number: true),
              _f('Times leaving the app allowed', _leaves, number: true),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Block and detect screenshots'),
                value: _block,
                onChanged: (v) => setState(() => _block = v),
              ),
              _f(
                'Redeem-code prefix',
                _prefix,
                key: const Key('challenge-prefix'),
                hint: live
                    ? 'A live challenge keeps its prefix.'
                    : '2 to 6 capital letters, e.g. SPR gives SPR-7KQX.',
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: DeskColors.danger),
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
          key: const Key('challenge-save'),
          onPressed: _busy ? null : () => unawaited(_save()),
          child: Text(_busy ? 'Saving' : 'Save'),
        ),
      ],
    );
  }
}
