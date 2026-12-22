import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/subject_groups.dart';

/// One tile per Group or Paper with its own progress bar ("3 of 12 lamps lit"). Tapping a tile shows only that
/// group on the map; tapping it again shows everything. Nothing is locked.
class GroupProgressStrip extends StatelessWidget {
  const GroupProgressStrip({
    super.key,
    required this.groups,
    required this.selected,
    required this.onSelect,
  });

  final List<SubjectGroup> groups;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 640
            ? groups.length.clamp(1, 4)
            : (c.maxWidth >= 360 ? 2 : 1);
        final w = (c.maxWidth - (cols - 1) * HmSpace.sm) / cols;
        return Wrap(
          key: const Key('map-groups'),
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            for (final g in groups)
              SizedBox(
                width: w,
                child: HmCard(
                  key: Key('map-group-${g.label}'),
                  highlighted: selected == g.label,
                  padding: const EdgeInsets.all(HmSpace.md),
                  onTap: () => onSelect(selected == g.label ? null : g.label),
                  semanticLabel:
                      '${g.label}, ${g.lit} of ${g.total} lamps lit.${selected == g.label ? ' Selected.' : ''}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.label,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${g.lit} of ${g.total} lamps lit',
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: g.fraction,
                          minHeight: 6,
                          color: p.primary,
                          backgroundColor: p.primary.withValues(alpha: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
