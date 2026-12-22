//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class VerifyPaymentBody {
  /// Returns a new [VerifyPaymentBody] instance.
  VerifyPaymentBody({
    required this.paymentId,
    required this.signature,
  });

  String paymentId;

  String signature;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VerifyPaymentBody &&
    other.paymentId == paymentId &&
    other.signature == signature;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paymentId.hashCode) +
    (signature.hashCode);

  @override
  String toString() => 'VerifyPaymentBody[paymentId=$paymentId, signature=$signature]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'paymentId'] = this.paymentId;
      json[r'signature'] = this.signature;
    return json;
  }

  /// Returns a new [VerifyPaymentBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerifyPaymentBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "VerifyPaymentBody[$key]" is missing from JSON.');
        });
        assert(json[r'paymentId'] != null, 'Required key "VerifyPaymentBody[paymentId]" has a null value in JSON.');
        assert(json[r'signature'] != null, 'Required key "VerifyPaymentBody[signature]" has a null value in JSON.');
        return true;
      }());

      return VerifyPaymentBody(
        paymentId: mapValueOfType<String>(json, r'paymentId')!,
        signature: mapValueOfType<String>(json, r'signature')!,
      );
    }
    return null;
  }

  static List<VerifyPaymentBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VerifyPaymentBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerifyPaymentBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerifyPaymentBody> mapFromJson(dynamic json) {
    final map = <String, VerifyPaymentBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerifyPaymentBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerifyPaymentBody-objects as value to a dart map
  static Map<String, List<VerifyPaymentBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VerifyPaymentBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerifyPaymentBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'paymentId',
    'signature',
  };
}

