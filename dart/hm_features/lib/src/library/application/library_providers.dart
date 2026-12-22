import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// Glossary terms matching a search, or every published term for an empty search.
final glossaryProvider = FutureProvider.autoDispose
    .family<List<({String term, String meaning})>, String>((ref, q) async {
      final rows = await ref
          .watch(hmApiProvider)
          .searchGlossary(q.trim().isEmpty ? null : q.trim());
      return [
        for (final r in rows)
          if (r['term'] is String && r['meaning'] is String)
            (term: r['term'] as String, meaning: r['meaning'] as String),
      ];
    });
