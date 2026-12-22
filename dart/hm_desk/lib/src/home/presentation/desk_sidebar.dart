// The Desk sidebar: groups by job, collapsible in the full sidebar, sections with dividers in the icon rail, and the
// same list inside the phone drawer. Only sections the signed-in roles can open are passed in, so nothing is hidden here.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import 'desk_home.dart';
import 'desk_ui.dart';

enum DeskNavMode { full, rail, drawer }

/// Groups that are open in the sidebar. `null` means "not chosen yet", so the sidebar picks a sensible start. Kept in
/// memory for the session, so moving between pages never closes what you opened.
class DeskNavOpenNotifier extends Notifier<Set<String>?> {
  @override
  Set<String>? build() => null;
  void set(Set<String> v) => state = v;
}

final deskNavOpenProvider = NotifierProvider<DeskNavOpenNotifier, Set<String>?>(
  DeskNavOpenNotifier.new,
);

/// The sections grouped in sidebar order. Empty groups are left out.
List<(String, List<DeskSection>)> deskNavGroups(
  Iterable<DeskSection> sections,
) {
  final by = <String, List<DeskSection>>{};
  for (final s in sections) {
    (by[s.group] ??= []).add(s);
  }
  return [
    for (final g in deskGroupOrder)
      if (by[g] != null) (g, by[g]!),
  ];
}

String _count(int n) => n > 99 ? '99+' : '$n';

/// Roles with a plain label, in a stable order.
List<String> deskRoleChipIds(List<String> held) => [
  for (final r in deskRoleLabels.keys)
    if (held.contains(r)) r,
];

class DeskSidebar extends ConsumerStatefulWidget {
  const DeskSidebar({
    super.key,
    required this.sections,
    required this.current,
    required this.compact,
    required this.email,
    required this.roles,
    required this.onSelect,
    this.badges = const {},
  });

  final List<DeskSection> sections;
  final DeskSection current;

  /// True for the icon rail: no accordion, groups become divided sections.
  final bool compact;
  final String email;

  /// The signed-in role ids (for example `REVIEWER`), shown as chips in the footer.
  final List<String> roles;
  final ValueChanged<DeskSection> onSelect;

  /// Real waiting-work counts per section. A section with no entry shows no badge.
  final Map<DeskSection, int> badges;

  @override
  ConsumerState<DeskSidebar> createState() => _DeskSidebarState();
}

class _DeskSidebarState extends ConsumerState<DeskSidebar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openCurrent(init: true),
    );
  }

  @override
  void didUpdateWidget(DeskSidebar old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openCurrent());
    }
  }

  /// A small team (few sections) starts fully open; a bigger one opens only the group you are in. Either way the group of
  /// the current page is always open after you move.
  void _openCurrent({bool init = false}) {
    if (!mounted) return;
    final notifier = ref.read(deskNavOpenProvider.notifier);
    final open = ref.read(deskNavOpenProvider);
    final groups = deskNavGroups(widget.sections);
    if (open == null && init) {
      final small =
          widget.sections.where((s) => s.group != 'Overview').length <= 8;
      notifier.set({
        if (small)
          for (final (g, _) in groups) g,
        widget.current.group,
      });
      return;
    }
    if (open != null && !open.contains(widget.current.group)) {
      notifier.set({...open, widget.current.group});
    }
  }

  void _toggle(String group, Set<String> open) {
    final next = {...open};
    if (!next.remove(group)) next.add(group);
    ref.read(deskNavOpenProvider.notifier).set(next);
  }

  int _groupBadge(List<DeskSection> items) =>
      items.fold(0, (a, s) => a + (widget.badges[s] ?? 0));

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final groups = deskNavGroups(widget.sections);
    final open =
        ref.watch(deskNavOpenProvider) ?? {for (final (g, _) in groups) g};
    final reduce = MediaQuery.disableAnimationsOf(context);
    final children = <Widget>[];
    for (var i = 0; i < groups.length; i++) {
      final (g, items) = groups[i];
      final flat = g == 'Overview';
      if (compact) {
        if (i > 0) {
          children.add(
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              child: Divider(height: 1, color: DeskColors.border),
            ),
          );
        }
        for (final s in items) {
          children.add(_navItem(s, compact: true));
        }
        continue;
      }
      if (flat) {
        for (final s in items) {
          children.add(_navItem(s, compact: false));
        }
        continue;
      }
      final isOpen = open.contains(g);
      children.add(
        _GroupHeader(
          group: g,
          open: isOpen,
          hasCurrent: items.contains(widget.current),
          badge: isOpen ? 0 : _groupBadge(items),
          onTap: () => _toggle(g, open),
        ),
      );
      children.add(
        AnimatedSize(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: isOpen
              ? Column(
                  key: Key('nav-group-$g-items'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final s in items)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _navItem(s, compact: false),
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      );
    }
    return Container(
      width: compact ? 76 : 268,
      decoration: const BoxDecoration(
        color: DeskColors.bg,
        border: Border(right: BorderSide(color: DeskColors.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Brand(compact: compact),
            Expanded(
              child: FocusTraversalGroup(
                child: ListView(
                  key: const Key('desk-nav-list'),
                  padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
                  children: children,
                ),
              ),
            ),
            _Footer(compact: compact, email: widget.email, roles: widget.roles),
          ],
        ),
      ),
    );
  }

  Widget _navItem(DeskSection s, {required bool compact}) => _NavItem(
    section: s,
    active: s == widget.current,
    compact: compact,
    badge: widget.badges[s] ?? 0,
    onTap: () => widget.onSelect(s),
  );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(compact ? 0 : 22, 22, 12, 14),
    child: Row(
      mainAxisAlignment: compact
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        const HmPicture(HmPic.logo, width: 34, height: 34),
        if (!compact) ...[
          const SizedBox(width: 10),
          const Flexible(
            child: Text(
              'HeyMey',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: DeskColors.amber,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: DeskColors.border,
          ),
          const Flexible(
            child: Text(
              'Desk',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: DeskColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.group,
    required this.open,
    required this.hasCurrent,
    required this.badge,
    required this.onTap,
  });
  final String group;
  final bool open;
  final bool hasCurrent;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = hasCurrent ? DeskColors.amber : DeskColors.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Semantics(
        button: true,
        expanded: open,
        label: badge > 0 ? '$group, $badge waiting' : group,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          key: Key('nav-group-$group'),
          borderRadius: BorderRadius.circular(HmRadius.md),
          focusColor: const Color(0x22F5A524),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(deskGroupIcons[group], size: 18, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    group.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                if (badge > 0) ...[_CountPill(badge), const SizedBox(width: 6)],
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Icon(
                    Icons.expand_more_rounded,
                    size: 20,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.n);
  final int n;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: DeskColors.amber,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      _count(n),
      style: const TextStyle(
        color: Color(0xFF2B1A05),
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.active,
    required this.compact,
    required this.badge,
    required this.onTap,
  });
  final DeskSection section;
  final bool active;
  final bool compact;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? DeskColors.amber : DeskColors.text;
    final icon = Icon(section.icon, size: 21, color: color);
    final item = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 3),
      padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12, vertical: 10),
      decoration: BoxDecoration(
        color: active ? const Color(0x2EF5A524) : Colors.transparent,
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(
          color: active ? const Color(0xB3F5A524) : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisAlignment: compact
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          compact && badge > 0
              ? Badge(
                  key: Key('nav-badge-${section.name}'),
                  label: Text(_count(badge)),
                  child: icon,
                )
              : icon,
          if (!compact) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                section.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            if (badge > 0)
              KeyedSubtree(
                key: Key('nav-badge-${section.name}'),
                child: _CountPill(badge),
              ),
          ],
        ],
      ),
    );
    return Semantics(
      selected: active,
      button: true,
      label: badge > 0 ? '${section.label}, $badge waiting' : section.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: section.label,
        waitDuration: const Duration(milliseconds: 500),
        child: InkWell(
          key: Key('nav-${section.name}'),
          borderRadius: BorderRadius.circular(HmRadius.md),
          focusColor: const Color(0x22F5A524),
          onTap: onTap,
          child: item,
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.compact,
    required this.email,
    required this.roles,
  });
  final bool compact;
  final String email;
  final List<String> roles;

  @override
  Widget build(BuildContext context) {
    final ids = deskRoleChipIds(roles);
    final names = [for (final r in ids) deskRoleLabels[r]!];
    return Container(
      margin: const EdgeInsets.all(HmSpace.md),
      padding: const EdgeInsets.all(HmSpace.md),
      decoration: BoxDecoration(
        color: DeskColors.surface,
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(color: DeskColors.border),
      ),
      child: compact
          ? Tooltip(
              message: names.isEmpty ? email : '$email\n${names.join(', ')}',
              child: Center(child: _Initial(email: email)),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Initial(email: email),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DeskColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (ids.isEmpty)
                        const Text(
                          'No Desk role',
                          style: TextStyle(
                            color: DeskColors.muted,
                            fontSize: 12,
                          ),
                        )
                      else
                        Wrap(
                          key: const Key('desk-roles'),
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final r in ids)
                              KeyedSubtree(
                                key: Key('desk-role-$r'),
                                child: DeskChip(
                                  deskRoleLabels[r]!,
                                  color: r == 'ADMIN'
                                      ? DeskColors.danger
                                      : DeskColors.amber,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.email});
  final String email;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 18,
    backgroundColor: DeskColors.amber,
    child: Text(
      email.isEmpty ? '?' : email[0].toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF2B1A05),
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}
