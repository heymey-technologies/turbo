import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../application/library_providers.dart';

/// Library: the reference shelf. Official papers, written papers, saved items and the glossary of exam terms.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({
    super.key,
    this.onOpenPapers,
    this.onOpenWritten,
    this.onOpenSaved,
  });

  final VoidCallback? onOpenPapers;
  final VoidCallback? onOpenWritten;
  final VoidCallback? onOpenSaved;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _q = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final terms = ref.watch(glossaryProvider(_q));
    final q = _q.trim();
    final shelves = <(String, String, String, IconData, VoidCallback)>[
      if (widget.onOpenPapers != null)
        (
          'library-papers',
          'Question papers',
          'Official papers and answer keys',
          Icons.description_outlined,
          widget.onOpenPapers!,
        ),
      if (widget.onOpenWritten != null)
        (
          'library-written',
          'Written papers',
          'UPSC Mains, CA and CS, to read',
          Icons.article_outlined,
          widget.onOpenWritten!,
        ),
      if (widget.onOpenSaved != null)
        (
          'library-saved',
          'Saved',
          'Posts and questions you kept',
          Icons.bookmark_outline_rounded,
          widget.onOpenSaved!,
        ),
    ];
    return HmScreen(
      title: 'Library',
      body: ListView(
        key: const Key('library'),
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          for (final s in shelves)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: HmCard(
                key: Key(s.$1),
                onTap: s.$5,
                semanticLabel: '${s.$2}. ${s.$3}.',
                child: Row(
                  children: [
                    Icon(s.$4, color: p.primaryText, size: 28),
                    const SizedBox(width: HmSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$2,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            s.$3,
                            style: text.bodySmall?.copyWith(color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          const SizedBox(height: HmSpace.md),
          const HmSectionTitle('Glossary'),
          HmTextField(
            key: const Key('library-glossary-search'),
            label: 'Find a term',
            hint: 'For example: writ, repo rate',
            icon: Icons.search_rounded,
            controller: _search,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: HmSpace.md),
          terms.when(
            loading: () =>
                const HmSkeletonList(count: 3, label: 'Loading terms'),
            error: (e, _) => HmFailureView(
              error: e,
              onRetry: () => ref.invalidate(glossaryProvider(_q)),
            ),
            data: (list) => list.isEmpty
                ? HmEmptyView(
                    title: q.isEmpty
                        ? 'No terms published yet'
                        : 'No term matches "$q"',
                    message: q.isEmpty
                        ? 'Our team adds terms after checking each meaning.'
                        : 'Try a shorter word, or check the spelling.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final t in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: HmSpace.sm),
                          child: HmCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.term,
                                  style: text.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: HmSpace.xs),
                                Text(t.meaning, style: text.bodyMedium),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
