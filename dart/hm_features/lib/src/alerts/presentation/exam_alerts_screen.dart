import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../exam_hall/domain/exam_hall_models.dart' show formatIst;
import '../../feed/domain/feed_models.dart' show ago;
import '../../social/application/notices_controller.dart';
import '../../social/domain/social_models.dart';
import '../../social/presentation/notice_tile.dart';
import '../application/alerts_controller.dart';
import '../domain/alert_models.dart';

/// Notifications: official exam news first, then what other people did. Without [onOpenActivity] it is the plain
/// Exam Alerts list (INT-002-S17).
class ExamAlertsScreen extends ConsumerStatefulWidget {
  const ExamAlertsScreen({super.key, this.onOpenSettings, this.onOpenActivity});

  final VoidCallback? onOpenSettings;

  /// Opens the full activity inbox. Hidden when null.
  final VoidCallback? onOpenActivity;

  @override
  ConsumerState<ExamAlertsScreen> createState() => _ExamAlertsScreenState();
}

enum _Filter { all, exams, activity }

class _ExamAlertsScreenState extends ConsumerState<ExamAlertsScreen> {
  var _filter = _Filter.all;

  Future<void> _openOfficial(ExamAlertView a) async {
    final ok = await ref.read(linkOpenerProvider).open(a.officialUrl);
    if (!ok && mounted) {
      HmToast.of(
        context,
      ).show('Could not open the page.', kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(examAlertsProvider);
    final together = widget.onOpenActivity != null;
    final inbox = together ? ref.watch(noticesProvider) : null;
    return HmScreen(
      showAppBar: false,
      onRefresh: () async {
        ref.invalidate(noticesProvider);
        return ref.refresh(examAlertsProvider.future);
      },
      body: alerts.when(
        loading: () => const HmSkeletonList(label: 'Loading notifications'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(examAlertsProvider),
        ),
        data: (s) {
          final examList = ExamAlertsBody(
            items: s.items,
            hasMore: s.hasMore,
            loadingMore: s.loadingMore,
            onLoadMore: () => ref.read(examAlertsProvider.notifier).loadMore(),
            onOpenSettings: widget.onOpenSettings,
            onOpenOfficial: _openOfficial,
          );
          if (!together) return examList;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        [
                              for (final (f, label) in const [
                                (_Filter.all, 'All'),
                                (_Filter.exams, 'Exam alerts'),
                                (_Filter.activity, 'Activity'),
                              ])
                                ChoiceChip(
                                  key: Key('notifications-${f.name}'),
                                  label: Text(label),
                                  selected: _filter == f,
                                  onSelected: (_) =>
                                      setState(() => _filter = f),
                                ),
                            ]
                            .expand(
                              (w) => [w, const SizedBox(width: HmSpace.sm)],
                            )
                            .toList(),
                  ),
                ),
              ),
              Expanded(
                child: _filter == _Filter.exams
                    ? examList
                    : _feed(s.items, inbox!),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _feed(List<ExamAlertView> exams, AsyncValue<NoticesState> inbox) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final shownExams = _filter == _Filter.all
        ? exams.take(3).toList()
        : const <ExamAlertView>[];
    final activity = inbox.value?.items ?? const <NoticeView>[];
    Widget heading(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.lg,
        HmSpace.lg,
        HmSpace.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(label, style: text.titleMedium),
      ),
    );
    Widget row({
      required Key key,
      required IconData icon,
      required String title,
      required String meta,
      required bool unread,
      VoidCallback? onTap,
    }) => Material(
      color: unread ? p.primary.withValues(alpha: 0.12) : Colors.transparent,
      child: ListTile(
        key: key,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: HmSpace.lg,
          vertical: HmSpace.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: p.surface3,
          child: Icon(icon, color: p.primaryText),
        ),
        title: Text(
          title,
          style: text.bodyLarge?.copyWith(
            fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        subtitle: Text(
          meta,
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
        onTap: onTap,
      ),
    );
    return ListView(
      children: [
        if (shownExams.isNotEmpty) ...[
          heading('Exam alerts'),
          for (final a in shownExams)
            row(
              key: Key('notification-exam-${a.id}'),
              icon: Icons.campaign_rounded,
              title: a.title,
              meta:
                  '${AlertCopy.kind(a.kind)} · ${ago(a.publishedAt, now)} · Opens the official page',
              unread: now.difference(a.publishedAt).inDays < 2,
              onTap: () => _openOfficial(a),
            ),
          if (exams.length > shownExams.length)
            TextButton(
              onPressed: () => setState(() => _filter = _Filter.exams),
              child: const Text('See all exam alerts'),
            ),
        ],
        for (final MapEntry(key: group, value: rows) in groupNotices(
          activity,
          now,
        ).entries) ...[
          heading(group.label),
          for (final n in rows)
            NoticeTile(key: ValueKey(n.id), notice: n, now: now),
        ],
        if (activity.isNotEmpty)
          TextButton(
            key: const Key('alerts-open-activity'),
            onPressed: widget.onOpenActivity,
            child: const Text('See all activity'),
          ),
        if (inbox.isLoading && activity.isEmpty)
          const Padding(
            padding: EdgeInsets.all(HmSpace.xl),
            child: Center(child: HmSpinner(label: 'Loading activity')),
          ),
        if (inbox.hasError && activity.isEmpty)
          HmErrorView(
            message: messageOf(inbox.error!),
            onRetry: () => ref.invalidate(noticesProvider),
          ),
        if (shownExams.isEmpty &&
            activity.isEmpty &&
            !inbox.isLoading &&
            !inbox.hasError)
          const Padding(
            padding: EdgeInsets.all(HmSpace.xl),
            child: Text(
              'Nothing new yet. Official exam news and new followers show up here.',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

/// Layout only, for tests and goldens. A timeline (design/ui/24): Mey with a bell on top, then one tinted card
/// per alert with its date, an "Official" tag naming the site, and an "Open source" strip at the bottom.
class ExamAlertsBody extends StatelessWidget {
  const ExamAlertsBody({
    super.key,
    required this.items,
    required this.onOpenOfficial,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
    this.onOpenSettings,
  });

  /// Where to choose which alerts arrive. Gives the empty state a next step.
  final VoidCallback? onOpenSettings;
  final List<ExamAlertView> items;
  final void Function(ExamAlertView alert) onOpenOfficial;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final header = [
      const HmMey(HmPic.meyBell, size: 120),
      Text(
        'Exam Alerts',
        textAlign: TextAlign.center,
        style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: HmSpace.lg),
    ];
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          ...header,
          Text(
            'All quiet for now',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(
            AlertCopy.noAlerts,
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
          if (onOpenSettings != null) ...[
            const SizedBox(height: HmSpace.lg),
            HmSecondaryButton(
              key: const Key('alerts-empty-settings'),
              label: 'Choose my alerts',
              icon: Icons.tune,
              onPressed: onOpenSettings,
            ),
          ],
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(HmSpace.md, 0, HmSpace.lg, HmSpace.xl),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...header,
                for (var i = 0; i < items.length; i++)
                  HmEnter(
                    index: i.clamp(0, 6),
                    child: _TimelineRow(
                      alert: items[i],
                      first: i == 0,
                      last: i == items.length - 1 && !hasMore,
                      onOpen: () => onOpenOfficial(items[i]),
                    ),
                  ),
                if (hasMore)
                  Padding(
                    padding: const EdgeInsets.only(left: 40, top: HmSpace.sm),
                    child: HmSecondaryButton(
                      key: const Key('exam-alerts-more'),
                      label: loadingMore ? 'Loading…' : 'Show older alerts',
                      onPressed: loadingMore ? null : onLoadMore,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Card colours by kind: news is blue, date changes coral, results mint, answer keys amber, hall tickets cream.
/// In dark themes the pastels become tints of the dot colour over the surface, so cream text stays readable.
({Color fill, Color band, Color dot}) _tone(ExamAlertKindView k, HmPalette p) {
  final light = _lightTone(k);
  if (p.brightness == Brightness.light) return light;
  return (
    fill: Color.alphaBlend(light.dot.withValues(alpha: 0.16), p.surface),
    band: Color.alphaBlend(light.dot.withValues(alpha: 0.28), p.surface),
    dot: light.dot,
  );
}

({Color fill, Color band, Color dot}) _lightTone(ExamAlertKindView k) =>
    switch (k) {
      ExamAlertKindView.notification => (
        fill: const Color(0xFFD7E8FB),
        band: const Color(0xFFC0DAF7),
        dot: const Color(0xFF6AAEF0),
      ),
      ExamAlertKindView.dateChange => (
        fill: const Color(0xFFFFA48F),
        band: const Color(0xFFF7846C),
        dot: const Color(0xFFF2645A),
      ),
      ExamAlertKindView.result => (
        fill: HmTint.mint,
        band: const Color(0xFFC9ECD8),
        dot: const Color(0xFF2BB673),
      ),
      ExamAlertKindView.answerKey => (
        fill: HmTint.amber,
        band: const Color(0xFFFCE0B0),
        dot: const Color(0xFFF5A524),
      ),
      ExamAlertKindView.admitCard || ExamAlertKindView.other => (
        fill: const Color(0xFFEDEAE4),
        band: Colors.white,
        dot: const Color(0xFFC9C4BC),
      ),
    };

String _site(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  return host.startsWith('www.') ? host.substring(4) : host;
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.alert,
    required this.first,
    required this.last,
    required this.onOpen,
  });

  final ExamAlertView alert;
  final bool first;
  final bool last;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final tone = _tone(alert.kind, p);
    final a = alert;
    final site = _site(a.officialUrl);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: CustomPaint(
              painter: _RailPainter(
                dot: tone.dot,
                first: first,
                last: last,
                line: p.brightness == Brightness.light
                    ? const Color(0xFFCFC6B8)
                    : p.outline,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.md),
              child: DecoratedBox(
                key: Key('exam-alert-${a.id}'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(HmRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: p.shadow,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(HmRadius.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ColoredBox(
                        color: tone.fill,
                        child: Padding(
                          padding: const EdgeInsets.all(HmSpace.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  a.title,
                                  style: text.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: HmSpace.xs),
                              Wrap(
                                spacing: HmSpace.sm,
                                runSpacing: HmSpace.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '${AlertCopy.kind(a.kind)} · ${formatIst(a.publishedAt)}',
                                    style: text.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (site.isNotEmpty)
                                    HmTag(
                                      label: 'Official · $site',
                                      color: p.surface.withValues(alpha: 0.85),
                                      textColor: p.text,
                                      dense: true,
                                    ),
                                ],
                              ),
                              const SizedBox(height: HmSpace.sm),
                              Text(a.summary, style: text.bodyLarge),
                              const SizedBox(height: HmSpace.xs),
                              Text(
                                a.confirmLine,
                                style: text.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Material(
                        color: tone.band,
                        child: InkWell(
                          key: Key('exam-alert-open-${a.id}'),
                          onTap: onOpen,
                          child: Semantics(
                            button: true,
                            label:
                                'Open the official notice for ${a.title}. Opens your browser.',
                            child: ExcludeSemantics(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: HmSpace.lg,
                                  vertical: HmSpace.md,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'Open source',
                                      style: text.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: HmSpace.xs),
                                    const Icon(
                                      Icons.open_in_new_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The dotted rail with a ringed dot level with the card's title.
class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.dot,
    required this.first,
    required this.last,
    required this.line,
  });

  final Color dot;
  final bool first;
  final bool last;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    const y = 34.0;
    final x = size.width / 2 - 4;
    final dash = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final top = first ? y : 0.0;
    final bottom = last ? y : size.height;
    for (var d = top; d < bottom; d += 8) {
      canvas.drawLine(Offset(x, d), Offset(x, d + 2), dash);
    }
    canvas
      ..drawCircle(
        Offset(x, y),
        14,
        Paint()..color = dot.withValues(alpha: 0.25),
      )
      ..drawCircle(Offset(x, y), 9, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.dot != dot || old.first != first || old.last != last;
}
