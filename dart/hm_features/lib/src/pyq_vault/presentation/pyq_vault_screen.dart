import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import '../../growth/growth.dart';
import '../../practice/domain/practice_models.dart';
import '../../practice/domain/study_rules.dart';
import '../../practice/presentation/study_widgets.dart';
import '../../engage/application/engage_providers.dart'
    show routeOpenerProvider;
import '../application/pyq_providers.dart';
import 'request_paper_sheet.dart';

/// PYQ Vault (§19.4 Q31, §11, INT-002-S09): filters by year, subject, difficulty. Older years are Pro and
/// marked before a tap (§19.9 Q82, D-2026-10-22-20).
class PyqVaultScreen extends ConsumerWidget {
  const PyqVaultScreen({
    super.key,
    required this.examCode,
    required this.onPractise,
  });

  final String examCode;
  final ValueChanged<PyqFilter> onPractise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facets = ref.watch(pyqFacetsProvider(examCode));
    final filter = ref.watch(pyqFilterProvider);
    final page = ref.watch(pyqPageProvider((examCode, filter)));
    return HmScreen(
      title: 'PYQ Vault',
      body: facets.when(
        loading: () => const HmSkeletonList(label: 'Loading the PYQ Vault'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(pyqFacetsProvider(examCode)),
        ),
        data: (f) => PyqVaultBody(
          facets: f,
          filter: filter,
          page: page.value,
          loadingPage: page.isLoading,
          pageError: page.hasError ? messageOf(page.error!) : null,
          onFilter: ref.read(pyqFilterProvider.notifier).set,
          onPractise: () => onPractise(filter),
          onSeePro: () => ref.read(routeOpenerProvider)(context, '/store'),
          onOpenPapers: () => ref.read(routeOpenerProvider)(context, '/papers'),
          examCode: examCode,
        ),
      ),
    );
  }
}

class PyqVaultBody extends StatelessWidget {
  const PyqVaultBody({
    super.key,
    required this.facets,
    required this.filter,
    required this.onFilter,
    required this.onPractise,
    this.onSeePro,
    this.onOpenPapers,
    this.page,
    this.loadingPage = false,
    this.pageError,
    this.examCode,
  });

  final PyqFacetsView facets;
  final PyqFilter filter;
  final PyqPageView? page;
  final bool loadingPage;
  final String? pageError;

  /// When set, the foot of the list offers "Request this paper".
  final String? examCode;
  final ValueChanged<PyqFilter> onFilter;
  final VoidCallback onPractise;

  /// R31: opens the Pro screen from a locked year. Null hides the button (tests).
  final VoidCallback? onSeePro;

  /// Opens the question papers from an empty list. Null hides the button (tests).
  final VoidCallback? onOpenPapers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final yearLocked = facets.years.any(
      (y) => y.year == filter.year && y.locked,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.md,
        HmSpace.lg,
        HmSpace.xl,
      ),
      children: [
        // Warm light (BOLT-0117, design/ui/12). Each question says where it came from.
        const HmEnter(
          child: HmBentoHero(
            key: Key('pyq-hero'),
            eyebrow: 'Past papers',
            title: 'Real past-paper questions',
            message: 'Each one shows its paper and question number.',
            pic: HmPic.chest,
            picSize: 120,
          ),
        ),
        const SizedBox(height: HmSpace.xl),
        Semantics(header: true, child: Text('Year', style: text.titleSmall)),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All years'),
              selected: filter.year == null,
              onSelected: (_) => onFilter(filter.copyWith(year: () => null)),
            ),
            for (final y in facets.years)
              ChoiceChip(
                key: Key('pyq-year-${y.year}'),
                avatar: y.locked
                    ? const Icon(Icons.lock_outline, size: 16)
                    : null,
                label: Text(y.locked ? '${y.year} · Pro' : '${y.year}'),
                tooltip: y.locked ? '${y.year}, Pro' : '${y.year}, Free',
                selected: filter.year == y.year,
                onSelected: (_) =>
                    onFilter(filter.copyWith(year: () => y.year)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(header: true, child: Text('Subject', style: text.titleSmall)),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All subjects'),
              selected: filter.subjectCode == null,
              onSelected: (_) =>
                  onFilter(filter.copyWith(subjectCode: () => null)),
            ),
            for (final s in facets.subjects)
              ChoiceChip(
                label: Text(s.name),
                selected: filter.subjectCode == s.code,
                onSelected: (_) =>
                    onFilter(filter.copyWith(subjectCode: () => s.code)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text('Difficulty', style: text.titleSmall),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Any'),
              selected: filter.difficulty == null,
              onSelected: (_) =>
                  onFilter(filter.copyWith(difficulty: () => null)),
            ),
            for (var d = 1; d <= 5; d++)
              ChoiceChip(
                label: Text('$d'),
                tooltip: 'Difficulty $d of 5',
                selected: filter.difficulty == d,
                onSelected: (_) =>
                    onFilter(filter.copyWith(difficulty: () => d)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (yearLocked) const EarnedSeenMarker(EarnedTrigger.pyqLocked),
        if (yearLocked)
          const HmCard(
            child: Row(
              children: [
                TierChip(pro: true),
                SizedBox(width: 12),
                Expanded(child: Text(StudyCopy.pyqLocked)),
              ],
            ),
          )
        else
          HmPrimaryButton(
            key: const Key('pyq-practise'),
            label: 'Practice these',
            onPressed: onPractise,
          ),
        const SizedBox(height: 16),
        if (loadingPage) const HmLoadingView(label: 'Loading questions'),
        if (pageError != null) Text(pageError!),
        if (page != null &&
            !loadingPage &&
            pageError == null &&
            page!.items.isEmpty)
          HmEmptyView(
            key: const Key('pyq-empty'),
            title: 'No questions here yet',
            message:
                'Questions appear after our team checks each one against the official paper. Try another year or subject, or read the full question papers now.',
            actionLabel: onOpenPapers == null ? null : 'Open question papers',
            onAction: onOpenPapers,
          ),
        for (final item in page?.items ?? const <PyqItemView>[])
          ListTile(
            minTileHeight: 48,
            contentPadding: EdgeInsets.zero,
            leading: TierChip(pro: item.locked),
            title: Text(
              item.locked ? StudyCopy.pyqLocked : item.question.stem,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: item.question.tamil && !item.locked
                  ? const TextStyle(fontFamily: HmFonts.tamilContentOnly)
                  : null,
            ),
            subtitle: Text(item.question.source.line),
            trailing: item.locked && onSeePro != null
                ? HmGhostButton(
                    key: const Key('pyq-see-pro'),
                    label: 'See Pro',
                    onPressed: onSeePro,
                  )
                : null,
          ),
        if (examCode != null) ...[
          const SizedBox(height: HmSpace.lg),
          RequestPaperCard(examCode: examCode!),
        ],
      ],
    );
  }
}
