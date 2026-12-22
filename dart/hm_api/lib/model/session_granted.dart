//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SessionGranted {
  /// Returns a new [SessionGranted] instance.
  SessionGranted({
    required this.kind,
    required this.tokens,
    required this.isNewUser,
    required this.deletionCancelled,
    this.guestProgress,
    this.needsPassword,
  });

  SessionGrantedKindEnum kind;

  TokenPair tokens;

  bool isNewUser;

  bool deletionCancelled;

  SessionGrantedGuestProgressEnum? guestProgress;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? needsPassword;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SessionGranted &&
    other.kind == kind &&
    other.tokens == tokens &&
    other.isNewUser == isNewUser &&
    other.deletionCancelled == deletionCancelled &&
    other.guestProgress == guestProgress &&
    other.needsPassword == needsPassword;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (tokens.hashCode) +
    (isNewUser.hashCode) +
    (deletionCancelled.hashCode) +
    (guestProgress == null ? 0 : guestProgress!.hashCode) +
    (needsPassword == null ? 0 : needsPassword!.hashCode);

  @override
  String toString() => 'SessionGranted[kind=$kind, tokens=$tokens, isNewUser=$isNewUser, deletionCancelled=$deletionCancelled, guestProgress=$guestProgress, needsPassword=$needsPassword]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'tokens'] = this.tokens;
      json[r'isNewUser'] = this.isNewUser;
      json[r'deletionCancelled'] = this.deletionCancelled;
    if (this.guestProgress != null) {
      json[r'guestProgress'] = this.guestProgress;
    } else {
      json[r'guestProgress'] = null;
    }
    if (this.needsPassword != null) {
      json[r'needsPassword'] = this.needsPassword;
    } else {
      json[r'needsPassword'] = null;
    }
    return json;
  }

  /// Returns a new [SessionGranted] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SessionGranted? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SessionGranted[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "SessionGranted[kind]" has a null value in JSON.');
        assert(json[r'tokens'] != null, 'Required key "SessionGranted[tokens]" has a null value in JSON.');
        assert(json[r'isNewUser'] != null, 'Required key "SessionGranted[isNewUser]" has a null value in JSON.');
        assert(json[r'deletionCancelled'] != null, 'Required key "SessionGranted[deletionCancelled]" has a null value in JSON.');
        return true;
      }());

      return SessionGranted(
        kind: SessionGrantedKindEnum.fromJson(json[r'kind'])!,
        tokens: TokenPair.fromJson(json[r'tokens'])!,
        isNewUser: mapValueOfType<bool>(json, r'isNewUser')!,
        deletionCancelled: mapValueOfType<bool>(json, r'deletionCancelled')!,
        guestProgress: SessionGrantedGuestProgressEnum.fromJson(json[r'guestProgress']),
        needsPassword: mapValueOfType<bool>(json, r'needsPassword'),
      );
    }
    return null;
  }

  static List<SessionGranted> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SessionGranted>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SessionGranted.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SessionGranted> mapFromJson(dynamic json) {
    final map = <String, SessionGranted>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SessionGranted.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SessionGranted-objects as value to a dart map
  static Map<String, List<SessionGranted>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SessionGranted>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SessionGranted.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'tokens',
    'isNewUser',
    'deletionCancelled',
  };
}


class SessionGrantedKindEnum {
  /// Instantiate a new enum with the provided [value].
  const SessionGrantedKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const session = SessionGrantedKindEnum._(r'session');

  /// List of all possible values in this [enum][SessionGrantedKindEnum].
  static const values = <SessionGrantedKindEnum>[
    session,
  ];

  static SessionGrantedKindEnum? fromJson(dynamic value) => SessionGrantedKindEnumTypeTransformer().decode(value);

  static List<SessionGrantedKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SessionGrantedKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SessionGrantedKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SessionGrantedKindEnum] to String,
/// and [decode] dynamic data back to [SessionGrantedKindEnum].
class SessionGrantedKindEnumTypeTransformer {
  factory SessionGrantedKindEnumTypeTransformer() => _instance ??= const SessionGrantedKindEnumTypeTransformer._();

  const SessionGrantedKindEnumTypeTransformer._();

  String encode(SessionGrantedKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SessionGrantedKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SessionGrantedKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'session': return SessionGrantedKindEnum.session;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SessionGrantedKindEnumTypeTransformer] instance.
  static SessionGrantedKindEnumTypeTransformer? _instance;
}



class SessionGrantedGuestProgressEnum {
  /// Instantiate a new enum with the provided [value].
  const SessionGrantedGuestProgressEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const kept = SessionGrantedGuestProgressEnum._(r'kept');
  static const notMerged = SessionGrantedGuestProgressEnum._(r'not_merged');

  /// List of all possible values in this [enum][SessionGrantedGuestProgressEnum].
  static const values = <SessionGrantedGuestProgressEnum>[
    kept,
    notMerged,
  ];

  static SessionGrantedGuestProgressEnum? fromJson(dynamic value) => SessionGrantedGuestProgressEnumTypeTransformer().decode(value);

  static List<SessionGrantedGuestProgressEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SessionGrantedGuestProgressEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SessionGrantedGuestProgressEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SessionGrantedGuestProgressEnum] to String,
/// and [decode] dynamic data back to [SessionGrantedGuestProgressEnum].
class SessionGrantedGuestProgressEnumTypeTransformer {
  factory SessionGrantedGuestProgressEnumTypeTransformer() => _instance ??= const SessionGrantedGuestProgressEnumTypeTransformer._();

  const SessionGrantedGuestProgressEnumTypeTransformer._();

  String encode(SessionGrantedGuestProgressEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SessionGrantedGuestProgressEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SessionGrantedGuestProgressEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'kept': return SessionGrantedGuestProgressEnum.kept;
        case r'not_merged': return SessionGrantedGuestProgressEnum.notMerged;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SessionGrantedGuestProgressEnumTypeTransformer] instance.
  static SessionGrantedGuestProgressEnumTypeTransformer? _instance;
}


