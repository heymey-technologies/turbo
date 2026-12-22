import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// One line of the sharing notice (contract `InstituteSharedItem`).
@immutable
class SharedItem {
  const SharedItem({required this.key, required this.label});

  final String key;
  final String label;
}

/// What the institute may see, and what it never sees (contract `InstituteNotice`). The server owns the text and the
/// version; the app shows it as given and sends the version back with the learner's consent.
@immutable
class InstituteNotice {
  const InstituteNotice({
    required this.version,
    required this.shared,
    required this.notShared,
    required this.summary,
  });

  factory InstituteNotice.fromJson(Map<String, dynamic> j) => InstituteNotice(
    version: j['version'] as String,
    shared: [
      for (final s in (j['shared'] as List).cast<Map<String, dynamic>>())
        SharedItem(key: s['key'] as String, label: s['label'] as String),
    ],
    notShared: (j['notShared'] as List).cast<String>(),
    summary: j['summary'] as String,
  );

  final String version;
  final List<SharedItem> shared;
  final List<String> notShared;
  final String summary;
}

/// `POST /v1/institutes/preview` (contract `InstitutePreview`).
@immutable
class InstitutePreview {
  const InstitutePreview({
    required this.code,
    required this.institutionName,
    required this.batchName,
    required this.examCode,
    required this.notice,
  });

  factory InstitutePreview.fromJson(String code, Map<String, dynamic> j) =>
      InstitutePreview(
        code: code,
        institutionName: j['institutionName'] as String,
        batchName: j['batchName'] as String,
        examCode: j['examCode'] as String,
        notice: InstituteNotice.fromJson(j['notice'] as Map<String, dynamic>),
      );

  final String code;
  final String institutionName;
  final String batchName;
  final String examCode;
  final InstituteNotice notice;
}

/// `GET /v1/me/institute` (contract `MyInstitute`).
@immutable
class MyInstitute {
  const MyInstitute({
    required this.institutionName,
    required this.batchName,
    required this.examCode,
    required this.joinedAt,
    required this.seatEndsAt,
    required this.notice,
  });

  factory MyInstitute.fromJson(Map<String, dynamic> j) => MyInstitute(
    institutionName: j['institutionName'] as String,
    batchName: j['batchName'] as String,
    examCode: j['examCode'] as String,
    joinedAt: DateTime.parse(j['joinedAt'] as String),
    seatEndsAt: DateTime.parse(j['seatEndsAt'] as String),
    notice: InstituteNotice.fromJson(j['notice'] as Map<String, dynamic>),
  );

  final String institutionName;
  final String batchName;
  final String examCode;
  final DateTime joinedAt;

  /// The Pro seat ends here unless the institute renews it.
  final DateTime seatEndsAt;
  final InstituteNotice notice;
}

MyInstitute? _mine(Map<String, dynamic> j) => j['institute'] == null
    ? null
    : MyInstitute.fromJson(j['institute'] as Map<String, dynamic>);

/// My institute batch, or null when I am not in one.
final myInstituteProvider = FutureProvider.autoDispose<MyInstitute?>(
  (ref) async => _mine(await ref.watch(hmApiProvider).myInstitute()),
);

/// Codes are 6 to 12 letters and digits; spaces and case do not matter.
String? normaliseInstituteCode(String? raw) {
  final c = (raw ?? '').replaceAll(RegExp(r'\s'), '').toUpperCase();
  return RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(c) ? c : null;
}

Future<InstitutePreview> previewInstituteCode(HmApi api, String code) async =>
    InstitutePreview.fromJson(code, await api.previewInstituteCode(code));

/// Joins only with the learner's explicit consent; the notice version is the one they were shown.
Future<MyInstitute?> joinInstitute(
  HmApi api,
  InstitutePreview preview, {
  required bool consent,
}) async => _mine(
  await api.joinInstitute(
    code: preview.code,
    consent: consent,
    noticeVersion: preview.notice.version,
  ),
);

Future<bool> leaveInstitute(HmApi api) async =>
    (await api.leaveInstitute())['left'] == true;
