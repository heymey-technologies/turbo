//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageProvidersInner {
  /// Returns a new [EmailUsageProvidersInner] instance.
  EmailUsageProvidersInner({
    required this.provider,
    required this.configured,
    required this.role,
    required this.dailyLimit,
    required this.used,
    required this.percentUsed,
    required this.remaining,
    required this.level,
    required this.today,
    this.days = const [],
    this.byPurpose = const [],
  });

  EmailUsageProvidersInnerProviderEnum provider;

  bool configured;

  EmailUsageProvidersInnerRoleEnum role;

  int dailyLimit;

  int used;

  int? percentUsed;

  int remaining;

  EmailUsageProvidersInnerLevelEnum level;

  EmailUsageProvidersInnerToday today;

  List<EmailUsageProvidersInnerDaysInner> days;

  List<EmailUsageProvidersInnerByPurposeInner> byPurpose;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageProvidersInner &&
    other.provider == provider &&
    other.configured == configured &&
    other.role == role &&
    other.dailyLimit == dailyLimit &&
    other.used == used &&
    other.percentUsed == percentUsed &&
    other.remaining == remaining &&
    other.level == level &&
    other.today == today &&
    _deepEquality.equals(other.days, days) &&
    _deepEquality.equals(other.byPurpose, byPurpose);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (provider.hashCode) +
    (configured.hashCode) +
    (role.hashCode) +
    (dailyLimit.hashCode) +
    (used.hashCode) +
    (percentUsed == null ? 0 : percentUsed!.hashCode) +
    (remaining.hashCode) +
    (level.hashCode) +
    (today.hashCode) +
    (days.hashCode) +
    (byPurpose.hashCode);

  @override
  String toString() => 'EmailUsageProvidersInner[provider=$provider, configured=$configured, role=$role, dailyLimit=$dailyLimit, used=$used, percentUsed=$percentUsed, remaining=$remaining, level=$level, today=$today, days=$days, byPurpose=$byPurpose]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'provider'] = this.provider;
      json[r'configured'] = this.configured;
      json[r'role'] = this.role;
      json[r'dailyLimit'] = this.dailyLimit;
      json[r'used'] = this.used;
    if (this.percentUsed != null) {
      json[r'percentUsed'] = this.percentUsed;
    } else {
      json[r'percentUsed'] = null;
    }
      json[r'remaining'] = this.remaining;
      json[r'level'] = this.level;
      json[r'today'] = this.today;
      json[r'days'] = this.days;
      json[r'byPurpose'] = this.byPurpose;
    return json;
  }

  /// Returns a new [EmailUsageProvidersInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageProvidersInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageProvidersInner[$key]" is missing from JSON.');
        });
        assert(json[r'provider'] != null, 'Required key "EmailUsageProvidersInner[provider]" has a null value in JSON.');
        assert(json[r'configured'] != null, 'Required key "EmailUsageProvidersInner[configured]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "EmailUsageProvidersInner[role]" has a null value in JSON.');
        assert(json[r'dailyLimit'] != null, 'Required key "EmailUsageProvidersInner[dailyLimit]" has a null value in JSON.');
        assert(json[r'used'] != null, 'Required key "EmailUsageProvidersInner[used]" has a null value in JSON.');
        assert(json[r'remaining'] != null, 'Required key "EmailUsageProvidersInner[remaining]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "EmailUsageProvidersInner[level]" has a null value in JSON.');
        assert(json[r'today'] != null, 'Required key "EmailUsageProvidersInner[today]" has a null value in JSON.');
        assert(json[r'days'] != null, 'Required key "EmailUsageProvidersInner[days]" has a null value in JSON.');
        assert(json[r'byPurpose'] != null, 'Required key "EmailUsageProvidersInner[byPurpose]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageProvidersInner(
        provider: EmailUsageProvidersInnerProviderEnum.fromJson(json[r'provider'])!,
        configured: mapValueOfType<bool>(json, r'configured')!,
        role: EmailUsageProvidersInnerRoleEnum.fromJson(json[r'role'])!,
        dailyLimit: mapValueOfType<int>(json, r'dailyLimit')!,
        used: mapValueOfType<int>(json, r'used')!,
        percentUsed: mapValueOfType<int>(json, r'percentUsed'),
        remaining: mapValueOfType<int>(json, r'remaining')!,
        level: EmailUsageProvidersInnerLevelEnum.fromJson(json[r'level'])!,
        today: EmailUsageProvidersInnerToday.fromJson(json[r'today'])!,
        days: EmailUsageProvidersInnerDaysInner.listFromJson(json[r'days']),
        byPurpose: EmailUsageProvidersInnerByPurposeInner.listFromJson(json[r'byPurpose']),
      );
    }
    return null;
  }

  static List<EmailUsageProvidersInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageProvidersInner> mapFromJson(dynamic json) {
    final map = <String, EmailUsageProvidersInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageProvidersInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageProvidersInner-objects as value to a dart map
  static Map<String, List<EmailUsageProvidersInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageProvidersInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageProvidersInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'provider',
    'configured',
    'role',
    'dailyLimit',
    'used',
    'percentUsed',
    'remaining',
    'level',
    'today',
    'days',
    'byPurpose',
  };
}


class EmailUsageProvidersInnerProviderEnum {
  /// Instantiate a new enum with the provided [value].
  const EmailUsageProvidersInnerProviderEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const brevo = EmailUsageProvidersInnerProviderEnum._(r'brevo');
  static const smtp = EmailUsageProvidersInnerProviderEnum._(r'smtp');
  static const resend = EmailUsageProvidersInnerProviderEnum._(r'resend');

  /// List of all possible values in this [enum][EmailUsageProvidersInnerProviderEnum].
  static const values = <EmailUsageProvidersInnerProviderEnum>[
    brevo,
    smtp,
    resend,
  ];

  static EmailUsageProvidersInnerProviderEnum? fromJson(dynamic value) => EmailUsageProvidersInnerProviderEnumTypeTransformer().decode(value);

  static List<EmailUsageProvidersInnerProviderEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInnerProviderEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInnerProviderEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [EmailUsageProvidersInnerProviderEnum] to String,
/// and [decode] dynamic data back to [EmailUsageProvidersInnerProviderEnum].
class EmailUsageProvidersInnerProviderEnumTypeTransformer {
  factory EmailUsageProvidersInnerProviderEnumTypeTransformer() => _instance ??= const EmailUsageProvidersInnerProviderEnumTypeTransformer._();

  const EmailUsageProvidersInnerProviderEnumTypeTransformer._();

  String encode(EmailUsageProvidersInnerProviderEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a EmailUsageProvidersInnerProviderEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  EmailUsageProvidersInnerProviderEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'brevo': return EmailUsageProvidersInnerProviderEnum.brevo;
        case r'smtp': return EmailUsageProvidersInnerProviderEnum.smtp;
        case r'resend': return EmailUsageProvidersInnerProviderEnum.resend;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [EmailUsageProvidersInnerProviderEnumTypeTransformer] instance.
  static EmailUsageProvidersInnerProviderEnumTypeTransformer? _instance;
}



class EmailUsageProvidersInnerRoleEnum {
  /// Instantiate a new enum with the provided [value].
  const EmailUsageProvidersInnerRoleEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const primary = EmailUsageProvidersInnerRoleEnum._(r'primary');
  static const fallback = EmailUsageProvidersInnerRoleEnum._(r'fallback');
  static const unused = EmailUsageProvidersInnerRoleEnum._(r'unused');

  /// List of all possible values in this [enum][EmailUsageProvidersInnerRoleEnum].
  static const values = <EmailUsageProvidersInnerRoleEnum>[
    primary,
    fallback,
    unused,
  ];

  static EmailUsageProvidersInnerRoleEnum? fromJson(dynamic value) => EmailUsageProvidersInnerRoleEnumTypeTransformer().decode(value);

  static List<EmailUsageProvidersInnerRoleEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInnerRoleEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInnerRoleEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [EmailUsageProvidersInnerRoleEnum] to String,
/// and [decode] dynamic data back to [EmailUsageProvidersInnerRoleEnum].
class EmailUsageProvidersInnerRoleEnumTypeTransformer {
  factory EmailUsageProvidersInnerRoleEnumTypeTransformer() => _instance ??= const EmailUsageProvidersInnerRoleEnumTypeTransformer._();

  const EmailUsageProvidersInnerRoleEnumTypeTransformer._();

  String encode(EmailUsageProvidersInnerRoleEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a EmailUsageProvidersInnerRoleEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  EmailUsageProvidersInnerRoleEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'primary': return EmailUsageProvidersInnerRoleEnum.primary;
        case r'fallback': return EmailUsageProvidersInnerRoleEnum.fallback;
        case r'unused': return EmailUsageProvidersInnerRoleEnum.unused;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [EmailUsageProvidersInnerRoleEnumTypeTransformer] instance.
  static EmailUsageProvidersInnerRoleEnumTypeTransformer? _instance;
}



class EmailUsageProvidersInnerLevelEnum {
  /// Instantiate a new enum with the provided [value].
  const EmailUsageProvidersInnerLevelEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const ok = EmailUsageProvidersInnerLevelEnum._(r'ok');
  static const warn = EmailUsageProvidersInnerLevelEnum._(r'warn');
  static const full = EmailUsageProvidersInnerLevelEnum._(r'full');
  static const off = EmailUsageProvidersInnerLevelEnum._(r'off');

  /// List of all possible values in this [enum][EmailUsageProvidersInnerLevelEnum].
  static const values = <EmailUsageProvidersInnerLevelEnum>[
    ok,
    warn,
    full,
    off,
  ];

  static EmailUsageProvidersInnerLevelEnum? fromJson(dynamic value) => EmailUsageProvidersInnerLevelEnumTypeTransformer().decode(value);

  static List<EmailUsageProvidersInnerLevelEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInnerLevelEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInnerLevelEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [EmailUsageProvidersInnerLevelEnum] to String,
/// and [decode] dynamic data back to [EmailUsageProvidersInnerLevelEnum].
class EmailUsageProvidersInnerLevelEnumTypeTransformer {
  factory EmailUsageProvidersInnerLevelEnumTypeTransformer() => _instance ??= const EmailUsageProvidersInnerLevelEnumTypeTransformer._();

  const EmailUsageProvidersInnerLevelEnumTypeTransformer._();

  String encode(EmailUsageProvidersInnerLevelEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a EmailUsageProvidersInnerLevelEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  EmailUsageProvidersInnerLevelEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'ok': return EmailUsageProvidersInnerLevelEnum.ok;
        case r'warn': return EmailUsageProvidersInnerLevelEnum.warn;
        case r'full': return EmailUsageProvidersInnerLevelEnum.full;
        case r'off': return EmailUsageProvidersInnerLevelEnum.off;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [EmailUsageProvidersInnerLevelEnumTypeTransformer] instance.
  static EmailUsageProvidersInnerLevelEnumTypeTransformer? _instance;
}


