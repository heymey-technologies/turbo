//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTicket {
  /// Returns a new [DeskTicket] instance.
  DeskTicket({
    required this.ticket,
    required this.user,
    this.messages = const [],
    this.images = const [],
  });

  Ticket ticket;

  DeskTicketUser user;

  List<TicketMessage> messages;

  List<TicketImage> images;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTicket &&
    other.ticket == ticket &&
    other.user == user &&
    _deepEquality.equals(other.messages, messages) &&
    _deepEquality.equals(other.images, images);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ticket.hashCode) +
    (user.hashCode) +
    (messages.hashCode) +
    (images.hashCode);

  @override
  String toString() => 'DeskTicket[ticket=$ticket, user=$user, messages=$messages, images=$images]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ticket'] = this.ticket;
      json[r'user'] = this.user;
      json[r'messages'] = this.messages;
      json[r'images'] = this.images;
    return json;
  }

  /// Returns a new [DeskTicket] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTicket? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTicket[$key]" is missing from JSON.');
        });
        assert(json[r'ticket'] != null, 'Required key "DeskTicket[ticket]" has a null value in JSON.');
        assert(json[r'user'] != null, 'Required key "DeskTicket[user]" has a null value in JSON.');
        assert(json[r'messages'] != null, 'Required key "DeskTicket[messages]" has a null value in JSON.');
        assert(json[r'images'] != null, 'Required key "DeskTicket[images]" has a null value in JSON.');
        return true;
      }());

      return DeskTicket(
        ticket: Ticket.fromJson(json[r'ticket'])!,
        user: DeskTicketUser.fromJson(json[r'user'])!,
        messages: TicketMessage.listFromJson(json[r'messages']),
        images: TicketImage.listFromJson(json[r'images']),
      );
    }
    return null;
  }

  static List<DeskTicket> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTicket>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTicket.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTicket> mapFromJson(dynamic json) {
    final map = <String, DeskTicket>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTicket.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTicket-objects as value to a dart map
  static Map<String, List<DeskTicket>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTicket>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTicket.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ticket',
    'user',
    'messages',
    'images',
  };
}

