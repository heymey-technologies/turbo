//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StickerCodeLookup {
  /// Returns a new [StickerCodeLookup] instance.
  StickerCodeLookup({
    required this.code,
    required this.redeemed,
    required this.redeemedAt,
    required this.challengeDone,
    required this.challengeScore,
    required this.postDone,
    required this.post,
  });

  String? code;

  bool redeemed;

  DateTime? redeemedAt;

  bool challengeDone;

  StickerCodeLookupChallengeScore? challengeScore;

  bool postDone;

  StickerCodeLookupPost? post;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StickerCodeLookup &&
    other.code == code &&
    other.redeemed == redeemed &&
    other.redeemedAt == redeemedAt &&
    other.challengeDone == challengeDone &&
    other.challengeScore == challengeScore &&
    other.postDone == postDone &&
    other.post == post;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code == null ? 0 : code!.hashCode) +
    (redeemed.hashCode) +
    (redeemedAt == null ? 0 : redeemedAt!.hashCode) +
    (challengeDone.hashCode) +
    (challengeScore.hashCode) +
    (postDone.hashCode) +
    (post.hashCode);

  @override
  String toString() => 'StickerCodeLookup[code=$code, redeemed=$redeemed, redeemedAt=$redeemedAt, challengeDone=$challengeDone, challengeScore=$challengeScore, postDone=$postDone, post=$post]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.code != null) {
      json[r'code'] = this.code;
    } else {
      json[r'code'] = null;
    }
      json[r'redeemed'] = this.redeemed;
    if (this.redeemedAt != null) {
      json[r'redeemedAt'] = this.redeemedAt!.toUtc().toIso8601String();
    } else {
      json[r'redeemedAt'] = null;
    }
      json[r'challengeDone'] = this.challengeDone;
      json[r'challengeScore'] = this.challengeScore;
      json[r'postDone'] = this.postDone;
      json[r'post'] = this.post;
    return json;
  }

  /// Returns a new [StickerCodeLookup] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StickerCodeLookup? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StickerCodeLookup[$key]" is missing from JSON.');
        });
        assert(json[r'redeemed'] != null, 'Required key "StickerCodeLookup[redeemed]" has a null value in JSON.');
        assert(json[r'challengeDone'] != null, 'Required key "StickerCodeLookup[challengeDone]" has a null value in JSON.');
        assert(json[r'postDone'] != null, 'Required key "StickerCodeLookup[postDone]" has a null value in JSON.');
        return true;
      }());

      return StickerCodeLookup(
        code: mapValueOfType<String>(json, r'code'),
        redeemed: mapValueOfType<bool>(json, r'redeemed')!,
        redeemedAt: mapDateTime(json, r'redeemedAt', r''),
        challengeDone: mapValueOfType<bool>(json, r'challengeDone')!,
        challengeScore: StickerCodeLookupChallengeScore.fromJson(json[r'challengeScore']),
        postDone: mapValueOfType<bool>(json, r'postDone')!,
        post: StickerCodeLookupPost.fromJson(json[r'post']),
      );
    }
    return null;
  }

  static List<StickerCodeLookup> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StickerCodeLookup>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StickerCodeLookup.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StickerCodeLookup> mapFromJson(dynamic json) {
    final map = <String, StickerCodeLookup>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StickerCodeLookup.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StickerCodeLookup-objects as value to a dart map
  static Map<String, List<StickerCodeLookup>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StickerCodeLookup>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StickerCodeLookup.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'redeemed',
    'redeemedAt',
    'challengeDone',
    'challengeScore',
    'postDone',
    'post',
  };
}

