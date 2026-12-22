//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceAttention {
  /// Returns a new [FinanceAttention] instance.
  FinanceAttention({
    this.items = const [],
  });

  List<FinanceAttentionItemsInner> items;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceAttention &&
    _deepEquality.equals(other.items, items);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode);

  @override
  String toString() => 'FinanceAttention[items=$items]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    return json;
  }

  /// Returns a new [FinanceAttention] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceAttention? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceAttention[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "FinanceAttention[items]" has a null value in JSON.');
        return true;
      }());

      return FinanceAttention(
        items: FinanceAttentionItemsInner.listFromJson(json[r'items']),
      );
    }
    return null;
  }

  static List<FinanceAttention> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceAttention>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceAttention.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceAttention> mapFromJson(dynamic json) {
    final map = <String, FinanceAttention>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceAttention.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceAttention-objects as value to a dart map
  static Map<String, List<FinanceAttention>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceAttention>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceAttention.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
  };
}

