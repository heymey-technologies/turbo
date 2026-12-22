//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AddSquadMembersResultSkippedInner {
  /// Returns a new [AddSquadMembersResultSkippedInner] instance.
  AddSquadMembersResultSkippedInner({
    required this.userId,
    required this.reason,
  });

  String userId;

  AddSquadMembersResultSkippedInnerReasonEnum reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddSquadMembersResultSkippedInner &&
    other.userId == userId &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'AddSquadMembersResultSkippedInner[userId=$userId, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [AddSquadMembersResultSkippedInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddSquadMembersResultSkippedInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AddSquadMembersResultSkippedInner[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "AddSquadMembersResultSkippedInner[userId]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "AddSquadMembersResultSkippedInner[reason]" has a null value in JSON.');
        return true;
      }());

      return AddSquadMembersResultSkippedInner(
        userId: mapValueOfType<String>(json, r'userId')!,
        reason: AddSquadMembersResultSkippedInnerReasonEnum.fromJson(json[r'reason'])!,
      );
    }
    return null;
  }

  static List<AddSquadMembersResultSkippedInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddSquadMembersResultSkippedInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddSquadMembersResultSkippedInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddSquadMembersResultSkippedInner> mapFromJson(dynamic json) {
    final map = <String, AddSquadMembersResultSkippedInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddSquadMembersResultSkippedInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddSquadMembersResultSkippedInner-objects as value to a dart map
  static Map<String, List<AddSquadMembersResultSkippedInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddSquadMembersResultSkippedInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddSquadMembersResultSkippedInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'reason',
  };
}


class AddSquadMembersResultSkippedInnerReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const AddSquadMembersResultSkippedInnerReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const alreadyIn = AddSquadMembersResultSkippedInnerReasonEnum._(r'already_in');
  static const notFound = AddSquadMembersResultSkippedInnerReasonEnum._(r'not_found');
  static const notContact = AddSquadMembersResultSkippedInnerReasonEnum._(r'not_contact');
  static const squadLimit = AddSquadMembersResultSkippedInnerReasonEnum._(r'squad_limit');
  static const full = AddSquadMembersResultSkippedInnerReasonEnum._(r'full');
  static const notAvailable = AddSquadMembersResultSkippedInnerReasonEnum._(r'not_available');

  /// List of all possible values in this [enum][AddSquadMembersResultSkippedInnerReasonEnum].
  static const values = <AddSquadMembersResultSkippedInnerReasonEnum>[
    alreadyIn,
    notFound,
    notContact,
    squadLimit,
    full,
    notAvailable,
  ];

  static AddSquadMembersResultSkippedInnerReasonEnum? fromJson(dynamic value) => AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer().decode(value);

  static List<AddSquadMembersResultSkippedInnerReasonEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddSquadMembersResultSkippedInnerReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddSquadMembersResultSkippedInnerReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AddSquadMembersResultSkippedInnerReasonEnum] to String,
/// and [decode] dynamic data back to [AddSquadMembersResultSkippedInnerReasonEnum].
class AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer {
  factory AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer() => _instance ??= const AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer._();

  const AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer._();

  String encode(AddSquadMembersResultSkippedInnerReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AddSquadMembersResultSkippedInnerReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AddSquadMembersResultSkippedInnerReasonEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'already_in': return AddSquadMembersResultSkippedInnerReasonEnum.alreadyIn;
        case r'not_found': return AddSquadMembersResultSkippedInnerReasonEnum.notFound;
        case r'not_contact': return AddSquadMembersResultSkippedInnerReasonEnum.notContact;
        case r'squad_limit': return AddSquadMembersResultSkippedInnerReasonEnum.squadLimit;
        case r'full': return AddSquadMembersResultSkippedInnerReasonEnum.full;
        case r'not_available': return AddSquadMembersResultSkippedInnerReasonEnum.notAvailable;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer] instance.
  static AddSquadMembersResultSkippedInnerReasonEnumTypeTransformer? _instance;
}


