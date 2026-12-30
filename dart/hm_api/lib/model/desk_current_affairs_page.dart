//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskCurrentAffairsPage {
  /// Returns a new [DeskCurrentAffairsPage] instance.
  DeskCurrentAffairsPage({
    required this.ready,
    this.items = const [],
    required this.nextCursor,
  });

  bool ready;

  List<DeskCurrentAffairsCard> items;

  String? nextCursor;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskCurrentAffairsPage &&
    other.ready == ready &&
    _deepEquality.equals(other.items, items) &&
    other.nextCursor == nextCursor;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ready.hashCode) +
    (items.hashCode) +
    (nextCursor == null ? 0 : nextCursor!.hashCode);

  @override
  String toString() => 'DeskCurrentAffairsPage[ready=$ready, items=$items, nextCursor=$nextCursor]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ready'] = this.ready;
      json[r'items'] = this.items;
    if (this.nextCursor != null) {
      json[r'nextCursor'] = this.nextCursor;
    } else {
      json[r'nextCursor'] = null;
    }
    return json;
  }

  /// Returns a new [DeskCurrentAffairsPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskCurrentAffairsPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskCurrentAffairsPage[$key]" is missing from JSON.');
        });
        assert(json[r'ready'] != null, 'Required key "DeskCurrentAffairsPage[ready]" has a null value in JSON.');
        assert(json[r'items'] != null, 'Required key "DeskCurrentAffairsPage[items]" has a null value in JSON.');
        return true;
      }());

      return DeskCurrentAffairsPage(
        ready: mapValueOfType<bool>(json, r'ready')!,
        items: DeskCurrentAffairsCard.listFromJson(json[r'items']),
        nextCursor: mapValueOfType<String>(json, r'nextCursor'),
      );
    }
    return null;
  }

  static List<DeskCurrentAffairsPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskCurrentAffairsPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskCurrentAffairsPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskCurrentAffairsPage> mapFromJson(dynamic json) {
    final map = <String, DeskCurrentAffairsPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskCurrentAffairsPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskCurrentAffairsPage-objects as value to a dart map
  static Map<String, List<DeskCurrentAffairsPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskCurrentAffairsPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskCurrentAffairsPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ready',
    'items',
    'nextCursor',
  };
}

