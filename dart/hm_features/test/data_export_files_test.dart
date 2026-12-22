import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hm_features/src/engage/application/data_export_files.dart';

void main() {
  final data = <String, dynamic>{
    'generatedAt': '2026-12-05T04:00:00.000Z',
    'account': {
      'displayName': 'Asha',
      'consents': {'analytics': false},
    },
    'content': {
      'posts': [
        {'body': 'Hello', 'hiddenAt': null},
      ],
    },
  };

  test('makes a JSON file and a readable text file named by day', () {
    final files = dataExportFiles(data, DateTime.utc(2026, 12, 5, 9));
    expect(files.map((f) => f.name), [
      'heymey-my-data-2026-12-05.json',
      'heymey-my-data-2026-12-05.txt',
    ]);
    expect(jsonDecode(utf8.decode(files[0].bytes)), data);
    expect(files[0].mimeType, 'application/json');
    expect(files[1].mimeType, 'text/plain');
  });

  test('the text copy reads in plain words', () {
    final text = readableDataExport(data);
    expect(text, startsWith('Your HeyMey data\nPrepared on 2026-12-05'));
    expect(text, contains('Display name: Asha'));
    expect(text, contains('Hidden at: not set'));
  });
}
