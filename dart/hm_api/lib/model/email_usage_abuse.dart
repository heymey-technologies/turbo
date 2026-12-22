//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageAbuse {
  /// Returns a new [EmailUsageAbuse] instance.
  EmailUsageAbuse({
    required this.guardEnabled,
    required this.refusedToday,
    this.refusedByReason = const [],
    required this.blocksActive,
    required this.disposableRefusalsToday,
    required this.budget,
  });

  bool guardEnabled;

  int refusedToday;

  List<EmailUsageAbuseRefusedByReasonInner> refusedByReason;

  int blocksActive;

  int disposableRefusalsToday;

  EmailUsageAbuseBudget budget;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageAbuse &&
    other.guardEnabled == guardEnabled &&
    other.refusedToday == refusedToday &&
    _deepEquality.equals(other.refusedByReason, refusedByReason) &&
    other.blocksActive == blocksActive &&
    other.disposableRefusalsToday == disposableRefusalsToday &&
    other.budget == budget;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (guardEnabled.hashCode) +
    (refusedToday.hashCode) +
    (refusedByReason.hashCode) +
    (blocksActive.hashCode) +
    (disposableRefusalsToday.hashCode) +
    (budget.hashCode);

  @override
  String toString() => 'EmailUsageAbuse[guardEnabled=$guardEnabled, refusedToday=$refusedToday, refusedByReason=$refusedByReason, blocksActive=$blocksActive, disposableRefusalsToday=$disposableRefusalsToday, budget=$budget]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'guardEnabled'] = this.guardEnabled;
      json[r'refusedToday'] = this.refusedToday;
      json[r'refusedByReason'] = this.refusedByReason;
      json[r'blocksActive'] = this.blocksActive;
      json[r'disposableRefusalsToday'] = this.disposableRefusalsToday;
      json[r'budget'] = this.budget;
    return json;
  }

  /// Returns a new [EmailUsageAbuse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageAbuse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageAbuse[$key]" is missing from JSON.');
        });
        assert(json[r'guardEnabled'] != null, 'Required key "EmailUsageAbuse[guardEnabled]" has a null value in JSON.');
        assert(json[r'refusedToday'] != null, 'Required key "EmailUsageAbuse[refusedToday]" has a null value in JSON.');
        assert(json[r'refusedByReason'] != null, 'Required key "EmailUsageAbuse[refusedByReason]" has a null value in JSON.');
        assert(json[r'blocksActive'] != null, 'Required key "EmailUsageAbuse[blocksActive]" has a null value in JSON.');
        assert(json[r'disposableRefusalsToday'] != null, 'Required key "EmailUsageAbuse[disposableRefusalsToday]" has a null value in JSON.');
        assert(json[r'budget'] != null, 'Required key "EmailUsageAbuse[budget]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageAbuse(
        guardEnabled: mapValueOfType<bool>(json, r'guardEnabled')!,
        refusedToday: mapValueOfType<int>(json, r'refusedToday')!,
        refusedByReason: EmailUsageAbuseRefusedByReasonInner.listFromJson(json[r'refusedByReason']),
        blocksActive: mapValueOfType<int>(json, r'blocksActive')!,
        disposableRefusalsToday: mapValueOfType<int>(json, r'disposableRefusalsToday')!,
        budget: EmailUsageAbuseBudget.fromJson(json[r'budget'])!,
      );
    }
    return null;
  }

  static List<EmailUsageAbuse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageAbuse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageAbuse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageAbuse> mapFromJson(dynamic json) {
    final map = <String, EmailUsageAbuse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageAbuse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageAbuse-objects as value to a dart map
  static Map<String, List<EmailUsageAbuse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageAbuse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageAbuse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'guardEnabled',
    'refusedToday',
    'refusedByReason',
    'blocksActive',
    'disposableRefusalsToday',
    'budget',
  };
}

