import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// One published card. [eventDate] is the day it happened, without a time.
@immutable
class CurrentAffairsCardView {
  const CurrentAffairsCardView({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.eventDate,
    required this.sourceName,
    required this.sourceUrl,
  });

  factory CurrentAffairsCardView.fromJson(Map<String, dynamic> j) =>
      CurrentAffairsCardView(
        id: '${j['id']}',
        title: '${j['title']}',
        summary: '${j['summary']}',
        category: currentAffairsCategories[j['category']] ?? 'Other',
        eventDate: DateTime.parse('${j['eventDate']}'),
        sourceName: '${j['sourceName']}',
        sourceUrl: '${j['sourceUrl']}',
      );

  final String id;
  final String title;
  final String summary;

  /// The name to show, for example "Economy".
  final String category;
  final DateTime eventDate;
  final String sourceName;
  final String sourceUrl;
}

@immutable
class CurrentAffairsState {
  const CurrentAffairsState({
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
  });

  final List<CurrentAffairsCardView> items;
  final String? nextCursor;
  final bool loadingMore;
}

/// Published cards of one category (null = all), newest event first.
class CurrentAffairsController extends AsyncNotifier<CurrentAffairsState> {
  CurrentAffairsController(this.category);

  final String? category;

  @override
  Future<CurrentAffairsState> build() => _page(const [], null);

  Future<CurrentAffairsState> _page(
    List<CurrentAffairsCardView> before,
    String? cursor,
  ) async {
    final page = await ref
        .read(hmApiProvider)
        .listCurrentAffairs(category: category, cursor: cursor);
    return CurrentAffairsState(
      items: [
        ...before,
        for (final j in page['items'] as List)
          CurrentAffairsCardView.fromJson((j as Map).cast<String, dynamic>()),
      ],
      nextCursor: page['nextCursor'] as String?,
    );
  }

  /// Adds the next page. On failure the list stays as it was and the error is passed on, so the screen can say why.
  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || now.nextCursor == null || now.loadingMore) return;
    state = AsyncData(
      CurrentAffairsState(
        items: now.items,
        nextCursor: now.nextCursor,
        loadingMore: true,
      ),
    );
    try {
      final next = await _page(now.items, now.nextCursor);
      if (ref.mounted) state = AsyncData(next);
    } on Object {
      if (ref.mounted) state = AsyncData(now);
      rethrow;
    }
  }
}

final currentAffairsProvider = AsyncNotifierProvider.autoDispose
    .family<CurrentAffairsController, CurrentAffairsState, String?>(
      CurrentAffairsController.new,
    );
