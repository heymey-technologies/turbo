// Flags and switches helpers (r22): search, the guided tour, the last-changed line and the change trail dialog.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';

class FlagsSearch extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

/// What staff typed in the search box above flags, switches and settings.
final flagsSearchProvider = NotifierProvider<FlagsSearch, String>(
  FlagsSearch.new,
);

const flagsTour = DeskTourDef(
  id: 'flags',
  title: 'Flags, switches and settings',
  steps: [
    DeskTourStep(
      icon: Icons.toggle_on_outlined,
      title: 'Change behaviour without a release',
      body:
          'Flags turn a feature on or off. Settings are numbers and short texts '
          'the app and server read live. Both exist so a mistake can be fixed '
          'in minutes, not in the next build.',
    ),
    DeskTourStep(
      icon: Icons.emergency_outlined,
      title: 'Emergency switches act at once',
      body:
          'Turning a switch on stops that part of the product within seconds. '
          'It needs a reason, which every staff member can see. Use it when '
          'something misbehaves, then turn it off when it is fixed.',
    ),
    DeskTourStep(
      icon: Icons.verified_outlined,
      title: 'Read the badge before you flip',
      body:
          'Each item says what flipping it does. "Not read by the server yet" '
          'means the feature is not built, so the change does nothing today. '
          'Money flags are locked: only the founder moves them.',
    ),
    DeskTourStep(
      icon: Icons.history_rounded,
      title: 'Every change is on record',
      body:
          'Each row shows who changed it last and when. Open History to see '
          'the full trail with the value before and after. Only Admins change '
          'flags and settings; Ops can change emergency switches.',
    ),
  ],
);

/// "Last changed by a@b.in, 2026-12-01" or "Never changed (default)".
String changedLine(Map<String, dynamic> x) {
  final at = DateTime.tryParse('${x['updatedAt']}');
  if (at == null) return 'Never changed. Using the default.';
  final by = x['updatedBy'];
  return 'Last changed${by == null ? '' : ' by $by'}, ${deskDay(at.toLocal())}';
}

bool matchesSearch(String q, Iterable<Object?> fields) {
  if (q.isEmpty) return true;
  final n = q.toLowerCase();
  return fields.any((f) => '$f'.toLowerCase().contains(n));
}

/// Items grouped under their `group`, groups sorted by name.
Map<String, List<Map<String, dynamic>>> groupItems(
  Iterable<Map<String, dynamic>> items,
) {
  final out = <String, List<Map<String, dynamic>>>{};
  for (final i in items) {
    out.putIfAbsent('${i['group'] ?? 'Other'}', () => []).add(i);
  }
  return Map.fromEntries(
    out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
}

class GroupHeading extends StatelessWidget {
  const GroupHeading(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(
      name.toUpperCase(),
      style: const TextStyle(
        color: DeskColors.muted,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    ),
  );
}

/// Opens the audit trail of one flag, switch or setting: when, who, and the value before and after.
Future<void> showChangesDialog(
  BuildContext context,
  WidgetRef ref,
  String kind,
  String key,
) => showDialog<void>(
  context: context,
  builder: (_) => HmDialog(
    backgroundColor: DeskColors.surface,
    title: Text(key),
    content: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480, maxHeight: 420),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(hmApiProvider).deskChanges(kind, key),
        builder: (c, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const DeskLoading();
          }
          if (snap.hasError) {
            return DeskState.error(message: deskError(snap.error!));
          }
          final rows = snap.data ?? const [];
          if (rows.isEmpty) {
            return const Text('No changes recorded yet.');
          }
          return ListView(
            shrinkWrap: true,
            children: [
              for (final r in rows)
                ListTile(
                  dense: true,
                  title: Text(
                    '${DateTime.tryParse('${r['at']}')?.toLocal().toString().substring(0, 16) ?? r['at']}  ${r['by'] ?? 'unknown'}',
                  ),
                  subtitle: Text(
                    '${r['before'] ?? 'default'}  →  ${r['after']}',
                  ),
                ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);

/// The "Not read by the server yet" chip, or nothing when the server reads it.
Widget enforcedBadge(Map<String, dynamic> x) => x['enforced'] == true
    ? const SizedBox.shrink()
    : const Padding(
        padding: EdgeInsets.only(top: 4),
        child: DeskChip(
          'Not read by the server yet',
          color: DeskColors.warning,
        ),
      );
