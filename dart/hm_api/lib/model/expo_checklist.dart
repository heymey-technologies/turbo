//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoChecklist {
  /// Returns a new [ExpoChecklist] instance.
  ExpoChecklist({
    this.steps = const [],
    required this.challenge,
    required this.post,
    required this.shareText,
    required this.stickerCode,
    required this.redeemed,
  });

  List<ExpoChecklistStep> steps;

  ExpoChecklistChallenge? challenge;

  ExpoChecklistPost? post;

  String? shareText;

  String? stickerCode;

  bool redeemed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoChecklist &&
    _deepEquality.equals(other.steps, steps) &&
    other.challenge == challenge &&
    other.post == post &&
    other.shareText == shareText &&
    other.stickerCode == stickerCode &&
    other.redeemed == redeemed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (steps.hashCode) +
    (challenge.hashCode) +
    (post.hashCode) +
    (shareText == null ? 0 : shareText!.hashCode) +
    (stickerCode == null ? 0 : stickerCode!.hashCode) +
    (redeemed.hashCode);

  @override
  String toString() => 'ExpoChecklist[steps=$steps, challenge=$challenge, post=$post, shareText=$shareText, stickerCode=$stickerCode, redeemed=$redeemed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'steps'] = this.steps;
      json[r'challenge'] = this.challenge;
      json[r'post'] = this.post;
    if (this.shareText != null) {
      json[r'shareText'] = this.shareText;
    } else {
      json[r'shareText'] = null;
    }
    if (this.stickerCode != null) {
      json[r'stickerCode'] = this.stickerCode;
    } else {
      json[r'stickerCode'] = null;
    }
      json[r'redeemed'] = this.redeemed;
    return json;
  }

  /// Returns a new [ExpoChecklist] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoChecklist? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoChecklist[$key]" is missing from JSON.');
        });
        assert(json[r'steps'] != null, 'Required key "ExpoChecklist[steps]" has a null value in JSON.');
        assert(json[r'redeemed'] != null, 'Required key "ExpoChecklist[redeemed]" has a null value in JSON.');
        return true;
      }());

      return ExpoChecklist(
        steps: ExpoChecklistStep.listFromJson(json[r'steps']),
        challenge: ExpoChecklistChallenge.fromJson(json[r'challenge']),
        post: ExpoChecklistPost.fromJson(json[r'post']),
        shareText: mapValueOfType<String>(json, r'shareText'),
        stickerCode: mapValueOfType<String>(json, r'stickerCode'),
        redeemed: mapValueOfType<bool>(json, r'redeemed')!,
      );
    }
    return null;
  }

  static List<ExpoChecklist> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChecklist>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChecklist.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoChecklist> mapFromJson(dynamic json) {
    final map = <String, ExpoChecklist>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoChecklist.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoChecklist-objects as value to a dart map
  static Map<String, List<ExpoChecklist>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoChecklist>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoChecklist.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'steps',
    'challenge',
    'post',
    'shareText',
    'stickerCode',
    'redeemed',
  };
}

