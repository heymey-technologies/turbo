//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SparksLedger {
  /// Returns a new [SparksLedger] instance.
  SparksLedger({
    required this.userId,
    required this.nickname,
    required this.balance,
    this.entries = const [],
  });

  String userId;

  String? nickname;

  int balance;

  List<SparksLedgerEntry> entries;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SparksLedger &&
    other.userId == userId &&
    other.nickname == nickname &&
    other.balance == balance &&
    _deepEquality.equals(other.entries, entries);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (nickname == null ? 0 : nickname!.hashCode) +
    (balance.hashCode) +
    (entries.hashCode);

  @override
  String toString() => 'SparksLedger[userId=$userId, nickname=$nickname, balance=$balance, entries=$entries]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
    if (this.nickname != null) {
      json[r'nickname'] = this.nickname;
    } else {
      json[r'nickname'] = null;
    }
      json[r'balance'] = this.balance;
      json[r'entries'] = this.entries;
    return json;
  }

  /// Returns a new [SparksLedger] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SparksLedger? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SparksLedger[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "SparksLedger[userId]" has a null value in JSON.');
        assert(json[r'balance'] != null, 'Required key "SparksLedger[balance]" has a null value in JSON.');
        assert(json[r'entries'] != null, 'Required key "SparksLedger[entries]" has a null value in JSON.');
        return true;
      }());

      return SparksLedger(
        userId: mapValueOfType<String>(json, r'userId')!,
        nickname: mapValueOfType<String>(json, r'nickname'),
        balance: mapValueOfType<int>(json, r'balance')!,
        entries: SparksLedgerEntry.listFromJson(json[r'entries']),
      );
    }
    return null;
  }

  static List<SparksLedger> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SparksLedger>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SparksLedger.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SparksLedger> mapFromJson(dynamic json) {
    final map = <String, SparksLedger>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SparksLedger.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SparksLedger-objects as value to a dart map
  static Map<String, List<SparksLedger>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SparksLedger>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SparksLedger.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'nickname',
    'balance',
    'entries',
  };
}

