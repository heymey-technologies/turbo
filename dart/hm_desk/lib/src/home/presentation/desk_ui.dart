// Desk design kit (design/ui/desk): warm dark surfaces, an amber hero with Mey, bento stat tiles and cards.
// Every Desk page is built from these pieces so all screens share one layout.
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

/// Desk colours are the design system's rich dark set ([HmRichDark]), the same values the app's dark
/// theme uses. Kept as a name so existing `DeskColors.x` call sites stay const.
typedef DeskColors = HmRichDark;

/// Width breakpoints for the shell and grids.
abstract final class DeskBreak {
  static const sidebar = 1100.0;
  static const rail = 720.0;
}

/// One stat tile in the row under the hero.
class DeskStat {
  const DeskStat({
    required this.label,
    required this.value,
    required this.icon,
    this.sub,
    this.subColor,
    this.valueColor,
    this.onTap,
  });
  final String label;
  final String value;
  final IconData icon;
  final String? sub;
  final Color? subColor;
  final Color? valueColor;
  final VoidCallback? onTap;
}

/// A standard Desk page: hero, stat tiles, then content cards. Pull to refresh when [onRefresh] is set.
class DeskPage extends StatelessWidget {
  const DeskPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.pic,
    this.actions = const [],
    this.stats = const [],
    this.children = const [],
    this.onRefresh,
    this.heroExtra,
  });

  final String title;
  final String subtitle;
  final HmPic pic;
  final List<Widget> actions;
  final List<DeskStat> stats;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final Widget? heroExtra;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= DeskBreak.rail;
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(wide ? 28 : 14, 20, wide ? 28 : 14, 40),
      children: [
        DeskHero(
          title: title,
          subtitle: subtitle,
          pic: pic,
          actions: actions,
          extra: heroExtra,
        ),
        if (stats.isNotEmpty) ...[
          const SizedBox(height: 20),
          DeskStatsRow(stats),
        ],
        for (final c in children) ...[const SizedBox(height: 20), c],
      ],
    );
    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1480),
        child: list,
      ),
    );
    return onRefresh == null
        ? body
        : RefreshIndicator(onRefresh: onRefresh!, child: body);
  }
}

class DeskHero extends StatelessWidget {
  const DeskHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.pic,
    this.actions = const [],
    this.extra,
  });

  final String title;
  final String subtitle;
  final HmPic pic;
  final List<Widget> actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final showPic = c.maxWidth >= 560;
        final small = c.maxWidth < 480;
        return Container(
          constraints: const BoxConstraints(minHeight: 170),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HmRadius.lg),
            gradient: const LinearGradient(
              colors: [Color(0xFF4A1D0E), Color(0xFF9A5310), DeskColors.amber],
              stops: [0, 0.55, 1],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40F5A524),
                blurRadius: 30,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(small ? 20 : 36, 24, 20, 24),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: DeskColors.text,
                        fontSize: small ? 24 : 32,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFF7E6CC),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (extra != null) ...[const SizedBox(height: 8), extra!],
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Wrap(spacing: 12, runSpacing: 10, children: actions),
                    ],
                  ],
                ),
              ),
              if (showPic) HmPicture(pic, height: 150, width: 170),
            ],
          ),
        );
      },
    );
  }
}

/// Stat tiles that reflow: 5 across on a laptop, 2 on a tablet, 1–2 on a phone.
class DeskStatsRow extends StatelessWidget {
  const DeskStatsRow(this.stats, {super.key});
  final List<DeskStat> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 16.0;
        final cols = (c.maxWidth / 200).floor().clamp(1, stats.length);
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final s in stats) SizedBox(width: w, child: _StatTile(s)),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.s);
  final DeskStat s;

  @override
  Widget build(BuildContext context) {
    return DeskCard(
      key: Key('stat-${s.label}'),
      onTap: s.onTap,
      semanticLabel: '${s.label}: ${s.value}',
      padding: const EdgeInsets.all(HmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(s.icon, size: 18, color: DeskColors.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              s.value,
              style: TextStyle(
                color: s.valueColor ?? DeskColors.text,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (s.sub != null) ...[
            const SizedBox(height: 4),
            Text(
              s.sub!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: s.subColor ?? DeskColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A bento card: surface, hairline border, 20 dp corners. Built on [HmPanel] so Desk and the app share it.
class DeskCard extends StatelessWidget {
  const DeskCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(HmSpace.xl),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => HmPanel(
    title: title,
    subtitle: subtitle,
    trailing: trailing,
    padding: padding,
    onTap: onTap,
    semanticLabel: semanticLabel,
    child: child,
  );
}

/// Lays cards out in columns that collapse on narrow screens. [flex] gives each card's share on wide screens.
class DeskGrid extends StatelessWidget {
  const DeskGrid({
    super.key,
    required this.children,
    this.flex,
    this.minWidth = 340,
  });
  final List<Widget> children;
  final List<int>? flex;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < minWidth * 2 || children.length == 1) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 20),
                children[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 20),
                Expanded(flex: flex?[i] ?? 1, child: children[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Desk's button: the design system's compact [HmButton] (amber filled, or outlined when not [primary]).
class DeskButton extends StatelessWidget {
  const DeskButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) => primary
      ? HmButton(label: label, onPressed: onPressed, icon: icon, busy: busy)
      : HmButton.secondary(
          label: label,
          onPressed: onPressed,
          icon: icon,
          busy: busy,
        );
}

/// A small coloured status chip ([HmStatusChip]).
class DeskChip extends StatelessWidget {
  const DeskChip(
    this.label, {
    super.key,
    this.color = DeskColors.amber,
    this.solid = false,
  });
  final String label;
  final Color color;
  final bool solid;

  @override
  Widget build(BuildContext context) =>
      HmStatusChip(label, color: color, solid: solid);
}

/// Empty, error and loading states with Mey.
class DeskState extends StatelessWidget {
  const DeskState({
    super.key,
    required this.message,
    this.pic = HmPic.meySleepy,
    this.actionLabel,
    this.onAction,
  });

  const DeskState.error({super.key, required this.message, this.onAction})
    : pic = HmPic.meyPuzzled,
      actionLabel = 'Try again';

  final String message;
  final HmPic pic;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HmPicture(pic, height: 96),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: DeskColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              DeskButton(
                label: actionLabel!,
                onPressed: onAction,
                primary: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DeskLoading extends StatelessWidget {
  const DeskLoading({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(HmSpace.xxxl),
    child: Center(child: HmSpinner(label: 'Loading')),
  );
}

/// A row in a list card: title, optional chip, trailing text.
class DeskRow extends StatelessWidget {
  const DeskRow({
    super.key,
    required this.title,
    this.subtitle,
    this.chip,
    this.trailing,
    this.leading,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final Widget? chip;
  final String? trailing;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HmRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DeskColors.border)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DeskColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DeskColors.muted,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
            if (chip != null) ...[const SizedBox(width: 8), chip!],
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Text(trailing!, style: const TextStyle(color: DeskColors.muted)),
            ],
            if (onTap != null) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.north_east_rounded,
                size: 16,
                color: DeskColors.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "14:05, 10 Dec" in India time.
String deskIst(String iso) {
  final t = DateTime.tryParse(iso);
  if (t == null) return '';
  final l = t.toUtc().add(const Duration(hours: 5, minutes: 30));
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(l.hour)}:${two(l.minute)}, ${l.day} ${months[l.month - 1]}';
}

/// "12m ago", "3h ago", "2d ago".
String deskAgo(String iso, {DateTime? now}) {
  final t = DateTime.tryParse(iso);
  if (t == null) return '';
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes}m ago';
  if (d.inDays < 1) return '${d.inHours}h ago';
  return '${d.inDays}d ago';
}
