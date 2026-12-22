//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperReview {
  /// Returns a new [DeskPaperReview] instance.
  DeskPaperReview({
    required this.confidence,
    required this.needsReview,
    required this.reviewState,
    this.autoCheckReasons = const [],
    required this.ocr,
    this.flags = const [],
    required this.duplicate,
    required this.topic,
    required this.other,
    required this.paper,
  });

  /// Minimum value: 0
  /// Maximum value: 1
  num confidence;

  bool needsReview;

  PaperReviewState reviewState;

  List<String> autoCheckReasons;

  bool ocr;

  List<String> flags;

  DeskPaperReviewDuplicate? duplicate;

  DeskPaperReviewTopic? topic;

  DeskPaperReviewOther? other;

  DeskPaperReviewPaper? paper;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperReview &&
    other.confidence == confidence &&
    other.needsReview == needsReview &&
    other.reviewState == reviewState &&
    _deepEquality.equals(other.autoCheckReasons, autoCheckReasons) &&
    other.ocr == ocr &&
    _deepEquality.equals(other.flags, flags) &&
    other.duplicate == duplicate &&
    other.topic == topic &&
    other.other == other &&
    other.paper == paper;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (confidence.hashCode) +
    (needsReview.hashCode) +
    (reviewState.hashCode) +
    (autoCheckReasons.hashCode) +
    (ocr.hashCode) +
    (flags.hashCode) +
    (duplicate.hashCode) +
    (topic.hashCode) +
    (other.hashCode) +
    (paper.hashCode);

  @override
  String toString() => 'DeskPaperReview[confidence=$confidence, needsReview=$needsReview, reviewState=$reviewState, autoCheckReasons=$autoCheckReasons, ocr=$ocr, flags=$flags, duplicate=$duplicate, topic=$topic, other=$other, paper=$paper]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'confidence'] = this.confidence;
      json[r'needsReview'] = this.needsReview;
      json[r'reviewState'] = this.reviewState;
      json[r'autoCheckReasons'] = this.autoCheckReasons;
      json[r'ocr'] = this.ocr;
      json[r'flags'] = this.flags;
      json[r'duplicate'] = this.duplicate;
      json[r'topic'] = this.topic;
      json[r'other'] = this.other;
      json[r'paper'] = this.paper;
    return json;
  }

  /// Returns a new [DeskPaperReview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperReview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperReview[$key]" is missing from JSON.');
        });
        assert(json[r'confidence'] != null, 'Required key "DeskPaperReview[confidence]" has a null value in JSON.');
        assert(json[r'needsReview'] != null, 'Required key "DeskPaperReview[needsReview]" has a null value in JSON.');
        assert(json[r'reviewState'] != null, 'Required key "DeskPaperReview[reviewState]" has a null value in JSON.');
        assert(json[r'autoCheckReasons'] != null, 'Required key "DeskPaperReview[autoCheckReasons]" has a null value in JSON.');
        assert(json[r'ocr'] != null, 'Required key "DeskPaperReview[ocr]" has a null value in JSON.');
        assert(json[r'flags'] != null, 'Required key "DeskPaperReview[flags]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperReview(
        confidence: num.parse('${json[r'confidence']}'),
        needsReview: mapValueOfType<bool>(json, r'needsReview')!,
        reviewState: PaperReviewState.fromJson(json[r'reviewState'])!,
        autoCheckReasons: json[r'autoCheckReasons'] is Iterable
            ? (json[r'autoCheckReasons'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        ocr: mapValueOfType<bool>(json, r'ocr')!,
        flags: json[r'flags'] is Iterable
            ? (json[r'flags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        duplicate: DeskPaperReviewDuplicate.fromJson(json[r'duplicate']),
        topic: DeskPaperReviewTopic.fromJson(json[r'topic']),
        other: DeskPaperReviewOther.fromJson(json[r'other']),
        paper: DeskPaperReviewPaper.fromJson(json[r'paper']),
      );
    }
    return null;
  }

  static List<DeskPaperReview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperReview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperReview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperReview> mapFromJson(dynamic json) {
    final map = <String, DeskPaperReview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperReview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperReview-objects as value to a dart map
  static Map<String, List<DeskPaperReview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperReview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperReview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'confidence',
    'needsReview',
    'reviewState',
    'autoCheckReasons',
    'ocr',
    'flags',
    'duplicate',
    'topic',
    'other',
    'paper',
  };
}

