import 'dart:convert';

import 'package:web/web.dart' as web;

/// Web: download the file through a data link. The browser or the phone then offers to open it in a calendar.
Future<bool> downloadFile(String name, String mime, String content) async {
  final href =
      'data:$mime;charset=utf-8;base64,${base64Encode(utf8.encode(content))}';
  final a = web.HTMLAnchorElement()
    ..href = href
    ..download = name;
  web.document.body?.append(a);
  a.click();
  a.remove();
  return true;
}
