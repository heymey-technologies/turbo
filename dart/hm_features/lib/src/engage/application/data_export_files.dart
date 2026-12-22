import 'dart:convert';

import '../../common/ports.dart';

/// Turns the `GET /v1/me/export` answer into two files the learner can save or share:
/// the full JSON and a plain-text copy that reads like a letter.
List<ShareFile> dataExportFiles(Map<String, dynamic> data, DateTime now) {
  final day = now.toUtc().toIso8601String().substring(0, 10);
  return [
    ShareFile(
      name: 'heymey-my-data-$day.json',
      mimeType: 'application/json',
      bytes: utf8.encode(const JsonEncoder.withIndent('  ').convert(data)),
    ),
    ShareFile(
      name: 'heymey-my-data-$day.txt',
      mimeType: 'text/plain',
      bytes: utf8.encode(readableDataExport(data)),
    ),
  ];
}

String readableDataExport(Map<String, dynamic> data) {
  final out = StringBuffer('Your HeyMey data\n');
  final at = data['generatedAt'];
  if (at is String) out.writeln('Prepared on $at');
  for (final e in data.entries) {
    if (e.key == 'generatedAt') continue;
    out
      ..writeln()
      ..writeln(_title(e.key))
      ..writeln('=' * _title(e.key).length);
    _write(out, e.value, 0);
  }
  return out.toString();
}

String _title(String key) {
  final spaced = key.replaceAllMapped(
    RegExp('([a-z])([A-Z])'),
    (m) => '${m[1]} ${m[2]!.toLowerCase()}',
  );
  final s = spaced.replaceAll('_', ' ');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

void _write(StringBuffer out, Object? v, int depth) {
  final pad = '  ' * depth;
  if (v is Map) {
    for (final e in v.entries) {
      final k = _title('${e.key}');
      final val = e.value;
      if (val is Map || val is List) {
        if ((val is Map && val.isEmpty) || (val is List && val.isEmpty)) {
          out.writeln('$pad$k: none');
        } else {
          out.writeln('$pad$k:');
          _write(out, val, depth + 1);
        }
      } else {
        out.writeln('$pad$k: ${val ?? 'not set'}');
      }
    }
  } else if (v is List) {
    for (final item in v) {
      if (item is Map || item is List) {
        out.writeln('$pad-');
        _write(out, item, depth + 1);
      } else {
        out.writeln('$pad- $item');
      }
    }
  } else {
    out.writeln('$pad${v ?? 'not set'}');
  }
}
