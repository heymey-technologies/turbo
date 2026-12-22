// Flags and switches > Settings: business numbers staff can change without a release (referral rewards, check-in
// reward, feed limits, price note). Only Admins edit; every key has a range checked by the API and audited.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';
import 'flags_parts.dart';

final settingsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).listSettings(),
);

class SettingsCard extends ConsumerWidget {
  const SettingsCard({super.key, required this.isAdmin});
  final bool isAdmin;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> s,
  ) async {
    final isInt = s['kind'] == 'int';
    final c = TextEditingController(text: '${s['value']}');
    final messenger = HmToast.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => HmDialog(
        title: Text('${s['key']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s['description']}'),
            TextField(
              key: const Key('setting-value'),
              controller: c,
              keyboardType: isInt ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                helperText: isInt
                    ? 'Whole number from ${s['min']} to ${s['max']}. '
                          'Default ${s['default']}.'
                    : 'Up to ${s['maxLength']} characters.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final text = c.text.trim();
    c.dispose();
    if (ok != true) return;
    final Object? value = isInt ? int.tryParse(text) : text;
    if (value == null) {
      messenger.show('Enter a whole number.', kind: HmToastKind.warning);
      return;
    }
    try {
      await ref.read(hmApiProvider).setSetting('${s['key']}', value);
      ref.invalidate(settingsProvider);
    } on Object catch (e) {
      messenger.show(
        e is HmApiException ? e.message : 'Something went wrong.',
        kind: HmToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(settingsProvider);
    final q = ref.watch(flagsSearchProvider);
    return DeskCard(
      title: 'Settings',
      subtitle: isAdmin
          ? 'Tap a value to change it. Changes apply within a minute and '
                'are recorded in the audit log.'
          : 'Only Admins change settings.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: e is HmApiException ? e.message : 'Something went wrong.',
          onAction: () => ref.invalidate(settingsProvider),
        ),
        data: (d) {
          final items = [
            for (final x in (d['items'] as List? ?? const []))
              if (x is Map &&
                  matchesSearch(q, [
                    x['key'],
                    x['description'],
                    x['group'],
                    x['effect'],
                  ]))
                Map<String, dynamic>.from(x),
          ];
          if (items.isEmpty) {
            return const Text('No setting matches your search.');
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final g in groupItems(items).entries) ...[
                GroupHeading(g.key),
                for (final x in g.value)
                  ListTile(
                    key: Key('setting-${x['key']}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text('${x['key']}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${x['description']}'),
                        Text('${x['effect']}'),
                        Text(
                          changedLine(x),
                          style: const TextStyle(fontSize: 12),
                        ),
                        TextButton(
                          key: Key('history-setting-${x['key']}'),
                          onPressed: () => showChangesDialog(
                            context,
                            ref,
                            'setting',
                            '${x['key']}',
                          ),
                          child: const Text('History'),
                        ),
                      ],
                    ),
                    trailing: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        '${x['value']}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    onTap: isAdmin ? () => _edit(context, ref, x) : null,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
