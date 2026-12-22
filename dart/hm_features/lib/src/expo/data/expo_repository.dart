import 'package:hm_core/hm_core.dart';

import '../domain/expo_models.dart';

/// Expo Challenge calls (BOLT-0111).
abstract interface class ExpoRepository {
  Future<ExpoChallenge> fetchChallenge();

  /// [idempotencyKey] stays the same for every retry of one attempt. [leftApp] counts how often the app went
  /// to the background during the challenge; [screenCaptures] how many screenshots or recordings the phone reported.
  Future<ExpoResult> submit(
    String challengeId,
    List<ExpoAnswer> answers, {
    required String idempotencyKey,
    int leftApp = 0,
    int screenCaptures = 0,
  });

  Future<StickerCode> myStickerCode();

  /// The stall checklist (D-2026-11-30-10). The server issues the code here once both steps are done.
  Future<ExpoChecklist> checklist();

  /// Posts the passed result to the feed, with an optional own [line]; returns the new checklist.
  Future<ExpoChecklist> shareResult({
    String? line,
    required String idempotencyKey,
  });

  String newIdempotencyKey();
}

class ApiExpoRepository implements ExpoRepository {
  ApiExpoRepository(this._api);

  final HmApi _api;

  @override
  Future<ExpoChallenge> fetchChallenge() async =>
      ExpoJson.challenge(await _api.startExpoChallenge());

  @override
  Future<ExpoResult> submit(
    String challengeId,
    List<ExpoAnswer> answers, {
    required String idempotencyKey,
    int leftApp = 0,
    int screenCaptures = 0,
  }) async => ExpoJson.result(
    await _api.submitExpoChallenge(
      challengeId,
      [for (final a in answers) a.toJson()],
      idempotencyKey: idempotencyKey,
      leftApp: leftApp,
      screenCaptures: screenCaptures,
    ),
  );

  @override
  Future<StickerCode> myStickerCode() async =>
      ExpoJson.sticker(await _api.getMyStickerCode());

  @override
  Future<ExpoChecklist> checklist() async =>
      parseExpoChecklist(await _api.getExpoChecklist());

  @override
  Future<ExpoChecklist> shareResult({
    String? line,
    required String idempotencyKey,
  }) async => parseExpoChecklist(
    await _api.shareExpoResult(line: line, idempotencyKey: idempotencyKey),
  );

  @override
  String newIdempotencyKey() => _api.newIdempotencyKey();
}
