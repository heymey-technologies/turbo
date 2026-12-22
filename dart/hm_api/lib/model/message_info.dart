//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MessageInfo {
  /// Returns a new [MessageInfo] instance.
  MessageInfo({
    required this.sentAt,
    required this.tick,
    required this.receiptsOn,
    this.seen = const [],
    this.delivered = const [],
    this.waiting = const [],
  });

  DateTime sentAt;

  MessageInfoTickEnum tick;

  bool receiptsOn;

  List<MessageInfoSeenInner> seen;

  List<MessageInfoSeenInner> delivered;

  List<MessageInfoSeenInner> waiting;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MessageInfo &&
    other.sentAt == sentAt &&
    other.tick == tick &&
    other.receiptsOn == receiptsOn &&
    _deepEquality.equals(other.seen, seen) &&
    _deepEquality.equals(other.delivered, delivered) &&
    _deepEquality.equals(other.waiting, waiting);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sentAt.hashCode) +
    (tick.hashCode) +
    (receiptsOn.hashCode) +
    (seen.hashCode) +
    (delivered.hashCode) +
    (waiting.hashCode);

  @override
  String toString() => 'MessageInfo[sentAt=$sentAt, tick=$tick, receiptsOn=$receiptsOn, seen=$seen, delivered=$delivered, waiting=$waiting]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sentAt'] = this.sentAt.toUtc().toIso8601String();
      json[r'tick'] = this.tick;
      json[r'receiptsOn'] = this.receiptsOn;
      json[r'seen'] = this.seen;
      json[r'delivered'] = this.delivered;
      json[r'waiting'] = this.waiting;
    return json;
  }

  /// Returns a new [MessageInfo] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MessageInfo? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MessageInfo[$key]" is missing from JSON.');
        });
        assert(json[r'sentAt'] != null, 'Required key "MessageInfo[sentAt]" has a null value in JSON.');
        assert(json[r'tick'] != null, 'Required key "MessageInfo[tick]" has a null value in JSON.');
        assert(json[r'receiptsOn'] != null, 'Required key "MessageInfo[receiptsOn]" has a null value in JSON.');
        assert(json[r'seen'] != null, 'Required key "MessageInfo[seen]" has a null value in JSON.');
        assert(json[r'delivered'] != null, 'Required key "MessageInfo[delivered]" has a null value in JSON.');
        assert(json[r'waiting'] != null, 'Required key "MessageInfo[waiting]" has a null value in JSON.');
        return true;
      }());

      return MessageInfo(
        sentAt: mapDateTime(json, r'sentAt', r'')!,
        tick: MessageInfoTickEnum.fromJson(json[r'tick'])!,
        receiptsOn: mapValueOfType<bool>(json, r'receiptsOn')!,
        seen: MessageInfoSeenInner.listFromJson(json[r'seen']),
        delivered: MessageInfoSeenInner.listFromJson(json[r'delivered']),
        waiting: MessageInfoSeenInner.listFromJson(json[r'waiting']),
      );
    }
    return null;
  }

  static List<MessageInfo> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MessageInfo>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MessageInfo.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MessageInfo> mapFromJson(dynamic json) {
    final map = <String, MessageInfo>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MessageInfo.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MessageInfo-objects as value to a dart map
  static Map<String, List<MessageInfo>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MessageInfo>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MessageInfo.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sentAt',
    'tick',
    'receiptsOn',
    'seen',
    'delivered',
    'waiting',
  };
}


class MessageInfoTickEnum {
  /// Instantiate a new enum with the provided [value].
  const MessageInfoTickEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sent = MessageInfoTickEnum._(r'sent');
  static const delivered = MessageInfoTickEnum._(r'delivered');
  static const seen = MessageInfoTickEnum._(r'seen');

  /// List of all possible values in this [enum][MessageInfoTickEnum].
  static const values = <MessageInfoTickEnum>[
    sent,
    delivered,
    seen,
  ];

  static MessageInfoTickEnum? fromJson(dynamic value) => MessageInfoTickEnumTypeTransformer().decode(value);

  static List<MessageInfoTickEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MessageInfoTickEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MessageInfoTickEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MessageInfoTickEnum] to String,
/// and [decode] dynamic data back to [MessageInfoTickEnum].
class MessageInfoTickEnumTypeTransformer {
  factory MessageInfoTickEnumTypeTransformer() => _instance ??= const MessageInfoTickEnumTypeTransformer._();

  const MessageInfoTickEnumTypeTransformer._();

  String encode(MessageInfoTickEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MessageInfoTickEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MessageInfoTickEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sent': return MessageInfoTickEnum.sent;
        case r'delivered': return MessageInfoTickEnum.delivered;
        case r'seen': return MessageInfoTickEnum.seen;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MessageInfoTickEnumTypeTransformer] instance.
  static MessageInfoTickEnumTypeTransformer? _instance;
}


