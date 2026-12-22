import 'package:material_ui/material_ui.dart';

/// Text for an unread count: "1" to "99", then "99+".
String hmBadgeText(int count) => count > 99 ? '99+' : '$count';

/// What a screen reader says for an unread count on [label], e.g. "Alerts, 3 unread".
String hmBadgeLabel(String label, int count) => count <= 0
    ? label
    : '$label, ${count > 99 ? 'more than 99' : count} unread';

/// A red unread-count pill on the top-right of [child] (release 2.1). Hidden at 0. The red is the same in light
/// and dark themes and keeps white text above 4.5:1 contrast. The number itself is excluded from semantics: the
/// control that owns the badge says the count in its own label (see [hmBadgeLabel]).
class HmCountBadge extends StatelessWidget {
  const HmCountBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  /// White on this red is 5.6:1.
  static const red = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: 11,
      height: 1.1,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: -6,
          end: -10,
          child: ExcludeSemantics(
            child: Container(
              key: const Key('hm-count-badge'),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: red,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              // The badge keeps its size at 200% text so it never covers the icon; the count is read aloud anyway.
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  hmBadgeText(count),
                  style: style,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
