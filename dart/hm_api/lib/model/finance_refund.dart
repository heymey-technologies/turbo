//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceRefund {
  /// Returns a new [FinanceRefund] instance.
  FinanceRefund({
    required this.id,
    required this.amountPaise,
    required this.reason,
    required this.note,
    required this.status,
    required this.razorpayRefundId,
    required this.createdAt,
  });

  String id;

  int amountPaise;

  String reason;

  String note;

  String status;

  String? razorpayRefundId;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceRefund &&
    other.id == id &&
    other.amountPaise == amountPaise &&
    other.reason == reason &&
    other.note == note &&
    other.status == status &&
    other.razorpayRefundId == razorpayRefundId &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (amountPaise.hashCode) +
    (reason.hashCode) +
    (note.hashCode) +
    (status.hashCode) +
    (razorpayRefundId == null ? 0 : razorpayRefundId!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'FinanceRefund[id=$id, amountPaise=$amountPaise, reason=$reason, note=$note, status=$status, razorpayRefundId=$razorpayRefundId, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'amountPaise'] = this.amountPaise;
      json[r'reason'] = this.reason;
      json[r'note'] = this.note;
      json[r'status'] = this.status;
    if (this.razorpayRefundId != null) {
      json[r'razorpayRefundId'] = this.razorpayRefundId;
    } else {
      json[r'razorpayRefundId'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [FinanceRefund] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceRefund? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceRefund[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FinanceRefund[id]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "FinanceRefund[amountPaise]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "FinanceRefund[reason]" has a null value in JSON.');
        assert(json[r'note'] != null, 'Required key "FinanceRefund[note]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "FinanceRefund[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "FinanceRefund[createdAt]" has a null value in JSON.');
        return true;
      }());

      return FinanceRefund(
        id: mapValueOfType<String>(json, r'id')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        note: mapValueOfType<String>(json, r'note')!,
        status: mapValueOfType<String>(json, r'status')!,
        razorpayRefundId: mapValueOfType<String>(json, r'razorpayRefundId'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<FinanceRefund> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceRefund>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceRefund.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceRefund> mapFromJson(dynamic json) {
    final map = <String, FinanceRefund>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceRefund.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceRefund-objects as value to a dart map
  static Map<String, List<FinanceRefund>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceRefund>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceRefund.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'amountPaise',
    'reason',
    'note',
    'status',
    'razorpayRefundId',
    'createdAt',
  };
}

