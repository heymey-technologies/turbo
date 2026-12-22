import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../store/application/cosmetics_controller.dart';
import '../application/profile_controller.dart';

class _Pick {
  const _Pick({
    required this.key,
    required this.name,
    required this.group,
    this.locked = false,
    this.reason,
  });

  final String key;
  final String name;
  final String group;
  final bool locked;
  final String? reason;
}

const _groupLabels = {'female': 'Female', 'male': 'Male'};

/// The avatar grid: pictures grouped Female and Male, a plain "No preference / Female / Male" choice that picks a
/// starting avatar from your account id, and a lock on anything you have not unlocked yet. Works offline: with no
/// catalogue it shows the pictures that ship in the app, all free.
class AvatarPickerPanel extends ConsumerStatefulWidget {
  const AvatarPickerPanel({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  ConsumerState<AvatarPickerPanel> createState() => _AvatarPickerPanelState();
}

class _AvatarPickerPanelState extends ConsumerState<AvatarPickerPanel> {
  late String _pref = HmAvatars.byKey(widget.selected)?.group ?? 'any';

  List<_Pick> _picks() {
    final catalogue = ref.watch(cosmeticsProvider).value;
    if (catalogue == null || catalogue.ofKind('avatar').isEmpty) {
      return [
        for (final a in HmAvatars.all)
          _Pick(key: a.key, name: a.name, group: a.group),
      ];
    }
    return [
      for (final i in catalogue.ofKind('avatar'))
        if (i.collection != null && _groupLabels.containsKey(i.collection))
          _Pick(
            key: i.key,
            name: i.name,
            group: i.collection!,
            locked: !i.owned,
            reason: i.lockedReason,
          ),
    ];
  }

  void _prefer(String pref) {
    setState(() => _pref = pref);
    if (pref == 'any') return;
    if (HmAvatars.byKey(widget.selected)?.group == pref) return;
    final id = ref.read(meProvider).value?.id ?? '';
    widget.onSelect(HmAvatars.defaultKey(id, group: pref));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final picks = _picks();
    final order = _pref == 'male' ? ['male', 'female'] : ['female', 'male'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick an avatar',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Start with the style you like, then tap any picture to try it.',
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.sm),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            for (final (key, label) in const [
              ('any', 'No preference'),
              ('female', 'Female'),
              ('male', 'Male'),
            ])
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: HmSizes.minTapTarget,
                ),
                child: ChoiceChip(
                  key: Key('avatar-pref-$key'),
                  label: Text(label),
                  selected: _pref == key,
                  onSelected: (_) => _prefer(key),
                ),
              ),
          ],
        ),
        for (final group in order) ...[
          const SizedBox(height: HmSpace.lg),
          Semantics(
            header: true,
            child: Text(
              _groupLabels[group]!,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [
              for (final pick in picks.where((x) => x.group == group))
                _Tile(
                  pick: pick,
                  selected: pick.key == widget.selected,
                  onTap: () {
                    if (pick.locked) {
                      HmToast.show(
                        context,
                        pick.reason ?? 'This avatar is locked.',
                        kind: HmToastKind.info,
                      );
                      return;
                    }
                    widget.onSelect(pick.key);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.pick,
    required this.selected,
    required this.onTap,
  });

  final _Pick pick;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${pick.name}, ${_groupLabels[pick.group]} avatar${pick.locked ? ', locked' : ''}',
      child: InkWell(
        key: Key('avatar-${pick.key}'),
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: HmModes.reduceMotion(context)
              ? Duration.zero
              : HmMotion.fast,
          width: 68,
          height: 68,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? p.primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: pick.locked ? 0.45 : 1,
                child: HmAvatar(avatarKey: pick.key, size: 56, ring: false),
              ),
              if (pick.locked)
                Icon(Icons.lock_rounded, size: 22, color: p.text),
            ],
          ),
        ),
      ),
    );
  }
}
