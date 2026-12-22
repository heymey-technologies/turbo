// Global Desk pieces (designs 37, 38): the notifications bell and the command palette (Ctrl/Cmd + K).
// Notifications are built from the live queue counts the signed-in roles can see; nothing is invented.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../sign_in/application/desk_sign_in_controller.dart';
import 'desk_home.dart';
import 'desk_notifications.dart';
import 'desk_ui.dart';

/// One line in the notifications drawer: a count of waiting work and where it lives.
typedef DeskNotice = ({String text, DeskSection section, int count});

/// Waiting work across every queue the roles can open. Each count comes from that queue's summary endpoint.
final deskNoticesProvider = FutureProvider.autoDispose<List<DeskNotice>>((
  ref,
) async {
  final held = ref.watch(deskSignInProvider).me?.roles ?? const <String>[];
  final api = ref.watch(hmApiProvider);
  bool can(DeskSection s) => s.openTo(held);
  int n(Map<String, dynamic> m, String k) => m[k] is int ? m[k] as int : 0;
  final out = <DeskNotice>[];
  Future<void> add(
    DeskSection s,
    Future<Map<String, dynamic>> Function() load,
    List<(String, String)> keys,
  ) async {
    if (!can(s)) return;
    try {
      final m = await load();
      for (final (k, text) in keys) {
        final c = n(m, k);
        if (c > 0) out.add((text: text, section: s, count: c));
      }
    } on Object {
      // A queue that fails to load is simply left out; its own page shows the error.
    }
  }

  await Future.wait([
    add(DeskSection.support, api.supportSummary, [
      ('waitingOnUs', 'help tickets waiting on us'),
    ]),
    add(DeskSection.moderation, api.moderationSummary, [
      ('autoFlagged', 'auto-flagged reports'),
      ('waiting', 'reports waiting'),
      ('appealsOpen', 'appeals open'),
    ]),
    add(DeskSection.review, api.reviewSummary, [
      ('questionsWaiting', 'questions to review'),
      ('lessonsWaiting', 'lessons to review'),
      ('reportsOpen', 'mistake reports open'),
    ]),
    add(DeskSection.opsHome, api.opsSummary, [
      ('pendingChanges', 'exam changes to approve'),
      ('draftsWaiting', 'Exam Alerts waiting approval'),
      ('switchesOn', 'emergency switches on'),
    ]),
  ]);
  return out;
});

/// The top-bar bell: the unread count, and one tap opens the notifications page.
class DeskBell extends ConsumerWidget {
  const DeskBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(deskUnreadProvider).value ?? 0;
    return IconButton(
      key: const Key('desk-bell'),
      tooltip: unread > 0 ? 'Notifications, $unread unread' : 'Notifications',
      onPressed: () =>
          ref.read(deskSectionProvider.notifier).go(DeskSection.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: const Icon(
          Icons.notifications_none_rounded,
          color: DeskColors.text,
        ),
      ),
    );
  }
}

/// Header search box that opens the command palette; Ctrl/Cmd + K anywhere does the same.
class DeskSearchButton extends ConsumerWidget {
  const DeskSearchButton({super.key, required this.sections});
  final List<DeskSection> sections;

  Future<void> open(BuildContext context, WidgetRef ref) async {
    final picked = await showDialog<DeskSection>(
      context: context,
      builder: (_) => DeskCommandPalette(sections: sections),
    );
    if (picked != null) ref.read(deskSectionProvider.notifier).go(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            open(context, ref),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            open(context, ref),
      },
      child: wide
          ? InkWell(
              key: const Key('desk-search'),
              borderRadius: BorderRadius.circular(HmRadius.md),
              onTap: () => open(context, ref),
              child: Container(
                width: 300,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(HmRadius.md),
                  border: Border.all(color: DeskColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: DeskColors.muted,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Go to a page…',
                        style: TextStyle(color: DeskColors.muted),
                      ),
                    ),
                    Text(
                      'Ctrl K',
                      style: TextStyle(color: DeskColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          : IconButton(
              key: const Key('desk-search'),
              tooltip: 'Go to a page',
              onPressed: () => open(context, ref),
              icon: const Icon(Icons.search_rounded, color: DeskColors.text),
            ),
    );
  }
}

/// Design 38: type to filter the pages your roles can open; Enter opens the first match.
class DeskCommandPalette extends StatefulWidget {
  const DeskCommandPalette({super.key, required this.sections});
  final List<DeskSection> sections;

  @override
  State<DeskCommandPalette> createState() => _DeskCommandPaletteState();
}

class _DeskCommandPaletteState extends State<DeskCommandPalette> {
  final _q = TextEditingController();

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<DeskSection> get _matches {
    final q = _q.text.trim().toLowerCase();
    return [
      for (final s in widget.sections)
        if (q.isEmpty ||
            s.label.toLowerCase().contains(q) ||
            s.group.toLowerCase().contains(q))
          s,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final m = _matches;
    return Dialog(
      backgroundColor: DeskColors.surface,
      alignment: const Alignment(0, -0.5),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(HmSpace.md),
              child: TextField(
                key: const Key('palette-input'),
                controller: _q,
                autofocus: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Type a page name: support, review, audit…',
                ),
                onSubmitted: (_) {
                  if (m.isNotEmpty) Navigator.pop(context, m.first);
                },
              ),
            ),
            Flexible(
              child: m.isEmpty
                  ? const DeskState(message: 'No page matches.')
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final s in m)
                          ListTile(
                            key: Key('palette-${s.name}'),
                            leading: Icon(s.icon, color: DeskColors.amber),
                            title: Text(s.label),
                            subtitle: Text(s.group),
                            onTap: () => Navigator.pop(context, s),
                          ),
                      ],
                    ),
            ),
            const Padding(
              padding: EdgeInsets.all(HmSpace.md),
              child: Text(
                'Enter opens the first match · Esc closes',
                style: TextStyle(color: DeskColors.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
