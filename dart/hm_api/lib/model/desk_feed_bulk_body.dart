//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedBulkBody {
  /// Returns a new [DeskFeedBulkBody] instance.
  DeskFeedBulkBody({
    required this.action,
    this.ids = const [],
    this.reasonShown,
    this.internalNote,
  });

  DeskFeedBulkBodyActionEnum action;

  List<String> ids;

  String? reasonShown;

  String? internalNote;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedBulkBody &&
    other.action == action &&
    _deepEquality.equals(other.ids, ids) &&
    other.reasonShown == reasonShown &&
    other.internalNote == internalNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (action.hashCode) +
    (ids.hashCode) +
    (reasonShown == null ? 0 : reasonShown!.hashCode) +
    (internalNote == null ? 0 : internalNote!.hashCode);

  @override
  String toString() => 'DeskFeedBulkBody[action=$action, ids=$ids, reasonShown=$reasonShown, internalNote=$internalNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'action'] = this.action;
      json[r'ids'] = this.ids;
    if (this.reasonShown != null) {
      json[r'reasonShown'] = this.reasonShown;
    } else {
      json[r'reasonShown'] = null;
    }
    if (this.internalNote != null) {
      json[r'internalNote'] = this.internalNote;
    } else {
      json[r'internalNote'] = null;
    }
    return json;
  }

  /// Returns a new [DeskFeedBulkBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedBulkBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedBulkBody[$key]" is missing from JSON.');
        });
        assert(json[r'action'] != null, 'Required key "DeskFeedBulkBody[action]" has a null value in JSON.');
        assert(json[r'ids'] != null, 'Required key "DeskFeedBulkBody[ids]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedBulkBody(
        action: DeskFeedBulkBodyActionEnum.fromJson(json[r'action'])!,
        ids: json[r'ids'] is Iterable
            ? (json[r'ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        reasonShown: mapValueOfType<String>(json, r'reasonShown'),
        internalNote: mapValueOfType<String>(json, r'internalNote'),
      );
    }
    return null;
  }

  static List<DeskFeedBulkBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedBulkBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedBulkBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedBulkBody> mapFromJson(dynamic json) {
    final map = <String, DeskFeedBulkBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedBulkBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedBulkBody-objects as value to a dart map
  static Map<String, List<DeskFeedBulkBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedBulkBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedBulkBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'action',
    'ids',
  };
}


class DeskFeedBulkBodyActionEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskFeedBulkBodyActionEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hide_ = DeskFeedBulkBodyActionEnum._(r'hide');
  static const restore = DeskFeedBulkBodyActionEnum._(r'restore');

  /// List of all possible values in this [enum][DeskFeedBulkBodyActionEnum].
  static const values = <DeskFeedBulkBodyActionEnum>[
    hide_,
    restore,
  ];

  static DeskFeedBulkBodyActionEnum? fromJson(dynamic value) => DeskFeedBulkBodyActionEnumTypeTransformer().decode(value);

  static List<DeskFeedBulkBodyActionEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedBulkBodyActionEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedBulkBodyActionEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskFeedBulkBodyActionEnum] to String,
/// and [decode] dynamic data back to [DeskFeedBulkBodyActionEnum].
class DeskFeedBulkBodyActionEnumTypeTransformer {
  factory DeskFeedBulkBodyActionEnumTypeTransformer() => _instance ??= const DeskFeedBulkBodyActionEnumTypeTransformer._();

  const DeskFeedBulkBodyActionEnumTypeTransformer._();

  String encode(DeskFeedBulkBodyActionEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskFeedBulkBodyActionEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskFeedBulkBodyActionEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hide': return DeskFeedBulkBodyActionEnum.hide_;
        case r'restore': return DeskFeedBulkBodyActionEnum.restore;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskFeedBulkBodyActionEnumTypeTransformer] instance.
  static DeskFeedBulkBodyActionEnumTypeTransformer? _instance;
}


