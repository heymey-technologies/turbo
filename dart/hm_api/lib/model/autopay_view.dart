//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AutopayView {
  /// Returns a new [AutopayView] instance.
  AutopayView({
    required this.id,
    required this.productId,
    required this.title,
    required this.status,
    required this.amountPaise,
    required this.currentPeriodEnd,
    required this.nextChargeAt,
    required this.cancelAtCycleEnd,
    required this.canCancel,
  });

  String id;

  String productId;

  String title;

  AutopayViewStatusEnum status;

  int amountPaise;

  DateTime? currentPeriodEnd;

  DateTime? nextChargeAt;

  bool cancelAtCycleEnd;

  bool canCancel;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AutopayView &&
    other.id == id &&
    other.productId == productId &&
    other.title == title &&
    other.status == status &&
    other.amountPaise == amountPaise &&
    other.currentPeriodEnd == currentPeriodEnd &&
    other.nextChargeAt == nextChargeAt &&
    other.cancelAtCycleEnd == cancelAtCycleEnd &&
    other.canCancel == canCancel;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (productId.hashCode) +
    (title.hashCode) +
    (status.hashCode) +
    (amountPaise.hashCode) +
    (currentPeriodEnd == null ? 0 : currentPeriodEnd!.hashCode) +
    (nextChargeAt == null ? 0 : nextChargeAt!.hashCode) +
    (cancelAtCycleEnd.hashCode) +
    (canCancel.hashCode);

  @override
  String toString() => 'AutopayView[id=$id, productId=$productId, title=$title, status=$status, amountPaise=$amountPaise, currentPeriodEnd=$currentPeriodEnd, nextChargeAt=$nextChargeAt, cancelAtCycleEnd=$cancelAtCycleEnd, canCancel=$canCancel]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'productId'] = this.productId;
      json[r'title'] = this.title;
      json[r'status'] = this.status;
      json[r'amountPaise'] = this.amountPaise;
    if (this.currentPeriodEnd != null) {
      json[r'currentPeriodEnd'] = this.currentPeriodEnd!.toUtc().toIso8601String();
    } else {
      json[r'currentPeriodEnd'] = null;
    }
    if (this.nextChargeAt != null) {
      json[r'nextChargeAt'] = this.nextChargeAt!.toUtc().toIso8601String();
    } else {
      json[r'nextChargeAt'] = null;
    }
      json[r'cancelAtCycleEnd'] = this.cancelAtCycleEnd;
      json[r'canCancel'] = this.canCancel;
    return json;
  }

  /// Returns a new [AutopayView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AutopayView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AutopayView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "AutopayView[id]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "AutopayView[productId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "AutopayView[title]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "AutopayView[status]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "AutopayView[amountPaise]" has a null value in JSON.');
        assert(json[r'cancelAtCycleEnd'] != null, 'Required key "AutopayView[cancelAtCycleEnd]" has a null value in JSON.');
        assert(json[r'canCancel'] != null, 'Required key "AutopayView[canCancel]" has a null value in JSON.');
        return true;
      }());

      return AutopayView(
        id: mapValueOfType<String>(json, r'id')!,
        productId: mapValueOfType<String>(json, r'productId')!,
        title: mapValueOfType<String>(json, r'title')!,
        status: AutopayViewStatusEnum.fromJson(json[r'status'])!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        currentPeriodEnd: mapDateTime(json, r'currentPeriodEnd', r''),
        nextChargeAt: mapDateTime(json, r'nextChargeAt', r''),
        cancelAtCycleEnd: mapValueOfType<bool>(json, r'cancelAtCycleEnd')!,
        canCancel: mapValueOfType<bool>(json, r'canCancel')!,
      );
    }
    return null;
  }

  static List<AutopayView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AutopayView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AutopayView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AutopayView> mapFromJson(dynamic json) {
    final map = <String, AutopayView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AutopayView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AutopayView-objects as value to a dart map
  static Map<String, List<AutopayView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AutopayView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AutopayView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'productId',
    'title',
    'status',
    'amountPaise',
    'currentPeriodEnd',
    'nextChargeAt',
    'cancelAtCycleEnd',
    'canCancel',
  };
}


class AutopayViewStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const AutopayViewStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const created = AutopayViewStatusEnum._(r'created');
  static const authenticated = AutopayViewStatusEnum._(r'authenticated');
  static const active = AutopayViewStatusEnum._(r'active');
  static const pending = AutopayViewStatusEnum._(r'pending');
  static const halted = AutopayViewStatusEnum._(r'halted');
  static const cancelled = AutopayViewStatusEnum._(r'cancelled');
  static const completed = AutopayViewStatusEnum._(r'completed');
  static const expired = AutopayViewStatusEnum._(r'expired');
  static const paused = AutopayViewStatusEnum._(r'paused');

  /// List of all possible values in this [enum][AutopayViewStatusEnum].
  static const values = <AutopayViewStatusEnum>[
    created,
    authenticated,
    active,
    pending,
    halted,
    cancelled,
    completed,
    expired,
    paused,
  ];

  static AutopayViewStatusEnum? fromJson(dynamic value) => AutopayViewStatusEnumTypeTransformer().decode(value);

  static List<AutopayViewStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AutopayViewStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AutopayViewStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AutopayViewStatusEnum] to String,
/// and [decode] dynamic data back to [AutopayViewStatusEnum].
class AutopayViewStatusEnumTypeTransformer {
  factory AutopayViewStatusEnumTypeTransformer() => _instance ??= const AutopayViewStatusEnumTypeTransformer._();

  const AutopayViewStatusEnumTypeTransformer._();

  String encode(AutopayViewStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AutopayViewStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AutopayViewStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'created': return AutopayViewStatusEnum.created;
        case r'authenticated': return AutopayViewStatusEnum.authenticated;
        case r'active': return AutopayViewStatusEnum.active;
        case r'pending': return AutopayViewStatusEnum.pending;
        case r'halted': return AutopayViewStatusEnum.halted;
        case r'cancelled': return AutopayViewStatusEnum.cancelled;
        case r'completed': return AutopayViewStatusEnum.completed;
        case r'expired': return AutopayViewStatusEnum.expired;
        case r'paused': return AutopayViewStatusEnum.paused;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AutopayViewStatusEnumTypeTransformer] instance.
  static AutopayViewStatusEnumTypeTransformer? _instance;
}


