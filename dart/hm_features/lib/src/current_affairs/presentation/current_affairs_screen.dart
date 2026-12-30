import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../application/current_affairs_controller.dart';

/// Current affairs: short cards our staff write from an official page and check before they show, grouped by the day
/// it happened. Each card links to that page.
class CurrentAffairsScreen extends ConsumerStatefulWidget {
  const CurrentAffairsScreen({super.key, this.onOpenAlerts});

  final VoidCallback? onOpenAlerts;

  @override
  ConsumerState<CurrentAffairsScreen> createState() =>
      _CurrentAffairsScreenState();
}

class _CurrentAffairsScreenState extends ConsumerState<CurrentAffairsScreen> {
  String? _category;

  Future<void> _open(CurrentAffairsCardView c) async {
    final ok = await ref.read(linkOpenerProvider).open(c.sourceUrl);
    if (!ok && mounted) {
      HmToast.of(
        context,
      ).show('Could not open the page.', kind: HmToastKind.error);
    }
  }

  Future<void> _more() async {
    try {
      await ref.read(currentAffairsProvider(_category).notifier).loadMore();
    } on Object catch (e) {
      if (mounted) showFailure(context, e, onRetry: _more);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(currentAffairsProvider(_category));
    final none = _category == null && (cards.value?.items.isEmpty ?? false);
    return HmScreen(
      title: 'Current affairs',
      onRefresh: () => ref.refresh(currentAffairsProvider(_category).future),
      body: none
          ? HmEmptyView(
              key: const Key('current-affairs-empty'),
              kind: HmIllustrationKind.book,
              title: 'No cards yet',
              message:
                  'Our team writes each card from an official page, and a person checks it before it shows '
                  'here. For official exam news, open Exam Alerts.',
              actionLabel: widget.onOpenAlerts == null
                  ? null
                  : 'Open Exam Alerts',
              onAction: widget.onOpenAlerts,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_category != null || cards.hasValue) _categories(),
                Expanded(
                  child: cards.when(
                    loading: () =>
                        const HmSkeletonList(label: 'Loading current affairs'),
                    error: (e, _) => HmFailureView(
                      error: e,
                      onRetry: () =>
                          ref.invalidate(currentAffairsProvider(_category)),
                    ),
                    data: (s) => s.items.isEmpty
                        ? HmEmptyView(
                            title:
                                'No cards in ${currentAffairsCategories[_category]}',
                            message:
                                'There are none from the last 60 days. Choose another topic.',
                          )
                        : _list(s),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _categories() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(
      horizontal: HmSpace.lg,
      vertical: HmSpace.sm,
    ),
    child: Row(
      children: [
        for (final MapEntry(key: code, value: label) in {
          null: 'All',
          ...currentAffairsCategories,
        }.entries)
          Padding(
            padding: const EdgeInsets.only(right: HmSpace.sm),
            child: ChoiceChip(
              key: Key('current-affairs-${code ?? 'all'}'),
              label: Text(label),
              selected: _category == code,
              onSelected: (_) => setState(() => _category = code),
            ),
          ),
      ],
    ),
  );

  Widget _list(CurrentAffairsState s) => ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(HmSpace.lg, 0, HmSpace.lg, HmSpace.xl),
    itemCount: s.items.length + (s.nextCursor == null ? 0 : 1),
    itemBuilder: (context, i) {
      if (i == s.items.length) {
        return HmSecondaryButton(
          key: const Key('current-affairs-more'),
          label: s.loadingMore ? 'Loading…' : 'Show older cards',
          onPressed: s.loadingMore ? null : _more,
        );
      }
      final c = s.items[i];
      final newDay = i == 0 || s.items[i - 1].eventDate != c.eventDate;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (newDay) HmSectionTitle(_day(c.eventDate)),
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: _Card(card: c, onOpen: () => _open(c)),
          ),
        ],
      );
    },
  );
}

/// "28 December 2026".
String _day(DateTime d) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

class _Card extends StatelessWidget {
  const _Card({required this.card, required this.onOpen});

  final CurrentAffairsCardView card;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final host = Uri.parse(card.sourceUrl).host.replaceFirst('www.', '');
    return HmCard(
      key: Key('current-affairs-card-${card.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HmTag(label: card.category, dense: true),
          const SizedBox(height: HmSpace.sm),
          Text(
            card.title,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.xs),
          Text(card.summary, style: text.bodyMedium),
          const SizedBox(height: HmSpace.sm),
          TextButton.icon(
            key: Key('current-affairs-source-${card.id}'),
            onPressed: onOpen,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text('Read it at ${card.sourceName} ($host)'),
          ),
        ],
      ),
    );
  }
}
