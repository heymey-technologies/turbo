//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MySubscription {
  /// Returns a new [MySubscription] instance.
  MySubscription({
    required this.plan,
    required this.proUntil,
    required this.addonUntil,
    required this.sparks,
    this.purchases = const [],
    this.autopay = const [],
    required this.preDebitNotice,
  });

  MySubscriptionPlanEnum plan;

  DateTime? proUntil;

  DateTime? addonUntil;

  int sparks;

  List<PurchaseView> purchases;

  List<AutopayView> autopay;

  String preDebitNotice;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MySubscription &&
    other.plan == plan &&
    other.proUntil == proUntil &&
    other.addonUntil == addonUntil &&
    other.sparks == sparks &&
    _deepEquality.equals(other.purchases, purchases) &&
    _deepEquality.equals(other.autopay, autopay) &&
    other.preDebitNotice == preDebitNotice;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (plan.hashCode) +
    (proUntil == null ? 0 : proUntil!.hashCode) +
    (addonUntil == null ? 0 : addonUntil!.hashCode) +
    (sparks.hashCode) +
    (purchases.hashCode) +
    (autopay.hashCode) +
    (preDebitNotice.hashCode);

  @override
  String toString() => 'MySubscription[plan=$plan, proUntil=$proUntil, addonUntil=$addonUntil, sparks=$sparks, purchases=$purchases, autopay=$autopay, preDebitNotice=$preDebitNotice]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'plan'] = this.plan;
    if (this.proUntil != null) {
      json[r'proUntil'] = this.proUntil!.toUtc().toIso8601String();
    } else {
      json[r'proUntil'] = null;
    }
    if (this.addonUntil != null) {
      json[r'addonUntil'] = this.addonUntil!.toUtc().toIso8601String();
    } else {
      json[r'addonUntil'] = null;
    }
      json[r'sparks'] = this.sparks;
      json[r'purchases'] = this.purchases;
      json[r'autopay'] = this.autopay;
      json[r'preDebitNotice'] = this.preDebitNotice;
    return json;
  }

  /// Returns a new [MySubscription] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MySubscription? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MySubscription[$key]" is missing from JSON.');
        });
        assert(json[r'plan'] != null, 'Required key "MySubscription[plan]" has a null value in JSON.');
        assert(json[r'sparks'] != null, 'Required key "MySubscription[sparks]" has a null value in JSON.');
        assert(json[r'purchases'] != null, 'Required key "MySubscription[purchases]" has a null value in JSON.');
        assert(json[r'autopay'] != null, 'Required key "MySubscription[autopay]" has a null value in JSON.');
        assert(json[r'preDebitNotice'] != null, 'Required key "MySubscription[preDebitNotice]" has a null value in JSON.');
        return true;
      }());

      return MySubscription(
        plan: MySubscriptionPlanEnum.fromJson(json[r'plan'])!,
        proUntil: mapDateTime(json, r'proUntil', r''),
        addonUntil: mapDateTime(json, r'addonUntil', r''),
        sparks: mapValueOfType<int>(json, r'sparks')!,
        purchases: PurchaseView.listFromJson(json[r'purchases']),
        autopay: AutopayView.listFromJson(json[r'autopay']),
        preDebitNotice: mapValueOfType<String>(json, r'preDebitNotice')!,
      );
    }
    return null;
  }

  static List<MySubscription> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MySubscription>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MySubscription.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MySubscription> mapFromJson(dynamic json) {
    final map = <String, MySubscription>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MySubscription.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MySubscription-objects as value to a dart map
  static Map<String, List<MySubscription>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MySubscription>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MySubscription.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'plan',
    'proUntil',
    'addonUntil',
    'sparks',
    'purchases',
    'autopay',
    'preDebitNotice',
  };
}


class MySubscriptionPlanEnum {
  /// Instantiate a new enum with the provided [value].
  const MySubscriptionPlanEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const free = MySubscriptionPlanEnum._(r'free');
  static const pro = MySubscriptionPlanEnum._(r'pro');

  /// List of all possible values in this [enum][MySubscriptionPlanEnum].
  static const values = <MySubscriptionPlanEnum>[
    free,
    pro,
  ];

  static MySubscriptionPlanEnum? fromJson(dynamic value) => MySubscriptionPlanEnumTypeTransformer().decode(value);

  static List<MySubscriptionPlanEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MySubscriptionPlanEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MySubscriptionPlanEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MySubscriptionPlanEnum] to String,
/// and [decode] dynamic data back to [MySubscriptionPlanEnum].
class MySubscriptionPlanEnumTypeTransformer {
  factory MySubscriptionPlanEnumTypeTransformer() => _instance ??= const MySubscriptionPlanEnumTypeTransformer._();

  const MySubscriptionPlanEnumTypeTransformer._();

  String encode(MySubscriptionPlanEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MySubscriptionPlanEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MySubscriptionPlanEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'free': return MySubscriptionPlanEnum.free;
        case r'pro': return MySubscriptionPlanEnum.pro;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MySubscriptionPlanEnumTypeTransformer] instance.
  static MySubscriptionPlanEnumTypeTransformer? _instance;
}


