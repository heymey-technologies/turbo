import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/track_models.dart';

/// Every exam HeyMey covers (plan v2 §2), from the public catalogue. Loading it also fills [examName]'s cache.
final tracksProvider = FutureProvider<List<TrackView>>((ref) async {
  final items = await ref.watch(hmApiProvider).listExams();
  final list = [for (final j in items) TrackView.fromJson(j)];
  _names
    ..clear()
    ..addAll({for (final t in list) t.code: t.name});
  return list;
});

final _names = <String, String>{};

/// A readable exam name for a code, from the catalogue once loaded (the shell loads it at start).
/// Before that: a tidy version of the code (ssc-cgl -> SSC CGL).
String examName(Object? code) {
  final c = '${code ?? ''}';
  final known = _names[c];
  if (known != null) return known;
  if (c.isEmpty) return '';
  return c
      .split('-')
      .map(
        (w) => w.length <= 5 && !RegExp(r'^\d').hasMatch(w) && w != 'group'
            ? w.toUpperCase()
            : '${w[0].toUpperCase()}${w.substring(1)}',
      )
      .join(' ');
}
