import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/reader_models.dart';

/// Saves reading progress, settings, highlights and notes on this device only. Nothing goes to
/// a server, so notes stay private and work offline.
abstract interface class ReaderStore {
  Future<ReaderState> load(String docId);
  Future<void> save(String docId, ReaderState state);
}

class KeyValueReaderStore implements ReaderStore {
  KeyValueReaderStore(this._kv);
  final SecureKeyValue _kv;

  /// A short, stable key per document. FNV-1a, because String.hashCode is not stable across runs
  /// on the web.
  static String keyFor(String docId) {
    var h = 0x811c9dc5;
    for (final c in docId.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return 'reader.v1.${h.toRadixString(16)}.${docId.length}';
  }

  @override
  Future<ReaderState> load(String docId) async {
    try {
      return ReaderState.decode(await _kv.read(keyFor(docId)));
    } on Object {
      return const ReaderState();
    }
  }

  @override
  Future<void> save(String docId, ReaderState state) =>
      _kv.write(keyFor(docId), state.encode());
}

final readerStoreProvider = Provider<ReaderStore>(
  (ref) => KeyValueReaderStore(ref.watch(secureKeyValueProvider)),
);
