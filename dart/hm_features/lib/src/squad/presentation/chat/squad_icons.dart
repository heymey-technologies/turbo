import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// The in-app group icons (server keys in `SQUAD_ICONS`). A squad never shows an uploaded photo.
const squadIconKeys = <String, IconData>{
  'lamp': Icons.lightbulb_rounded,
  'book': Icons.menu_book_rounded,
  'rocket': Icons.rocket_launch_rounded,
  'target': Icons.track_changes_rounded,
  'trophy': Icons.emoji_events_rounded,
  'flame': Icons.local_fire_department_rounded,
  'star': Icons.star_rounded,
  'brain': Icons.psychology_rounded,
  'owl': Icons.nightlight_round,
  'mountain': Icons.terrain_rounded,
  'compass': Icons.explore_rounded,
  'pencil': Icons.edit_rounded,
  'clock': Icons.schedule_rounded,
  'leaf': Icons.eco_rounded,
  'bolt': Icons.bolt_rounded,
  'heart': Icons.favorite_rounded,
};

const squadIconLabels = <String, String>{
  'lamp': 'Lamp',
  'book': 'Book',
  'rocket': 'Rocket',
  'target': 'Target',
  'trophy': 'Trophy',
  'flame': 'Flame',
  'star': 'Star',
  'brain': 'Brain',
  'owl': 'Night owl',
  'mountain': 'Mountain',
  'compass': 'Compass',
  'pencil': 'Pencil',
  'clock': 'Clock',
  'leaf': 'Leaf',
  'bolt': 'Bolt',
  'heart': 'Heart',
};

/// A rounded-square group avatar from the in-app icon set: a 3D glyph on a soft gradient tile in the squad's tint.
class SquadIconAvatar extends StatelessWidget {
  const SquadIconAvatar({super.key, required this.iconKey, this.size = 44});

  final String iconKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final keys = squadIconKeys.keys.toList();
    final tints = [p.primary, p.gold, p.flame, p.info, p.success, p.steady];
    final tint =
        tints[(keys.indexOf(iconKey).clamp(0, keys.length)) % tints.length];
    return HmGroupTile(
      icon: squadIconKeys[iconKey] ?? Icons.lightbulb_rounded,
      tint: tint,
      size: size,
      label: 'Group icon, ${squadIconLabels[iconKey] ?? 'Lamp'}',
    );
  }
}

/// Pick one icon from the gallery. Returns the key, or null when dismissed.
Future<String?> pickSquadIcon(BuildContext context, {required String current}) {
  return showHmSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.lg,
          0,
          HmSpace.lg,
          HmSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose a group icon',
              style: Theme.of(
                c,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: HmSpace.md),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: HmSpace.md,
                crossAxisSpacing: HmSpace.md,
                childAspectRatio: 0.82,
                children: [
                  for (final e in squadIconKeys.entries)
                    Semantics(
                      button: true,
                      selected: e.key == current,
                      label: squadIconLabels[e.key],
                      child: InkWell(
                        key: Key('icon-${e.key}'),
                        borderRadius: BorderRadius.circular(HmRadius.md),
                        onTap: () => Navigator.pop(c, e.key),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(HmRadius.md),
                            border: Border.all(
                              width: e.key == current ? 2 : 1,
                              color: e.key == current
                                  ? c.hm.primary
                                  : c.hm.outline.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SquadIconAvatar(iconKey: e.key, size: 48),
                              const SizedBox(height: HmSpace.xs),
                              Text(
                                squadIconLabels[e.key] ?? e.key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(c).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
