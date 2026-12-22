//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateProductBody {
  /// Returns a new [UpdateProductBody] instance.
  UpdateProductBody({
    this.title,
    this.description,
    this.pricePaise,
    this.badge,
    this.active,
    this.confirm,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  /// Minimum value: 100
  /// Maximum value: 10000000
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pricePaise;

  String? badge;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? confirm;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateProductBody &&
    other.title == title &&
    other.description == description &&
    other.pricePaise == pricePaise &&
    other.badge == badge &&
    other.active == active &&
    other.confirm == confirm;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (title == null ? 0 : title!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (pricePaise == null ? 0 : pricePaise!.hashCode) +
    (badge == null ? 0 : badge!.hashCode) +
    (active == null ? 0 : active!.hashCode) +
    (confirm == null ? 0 : confirm!.hashCode);

  @override
  String toString() => 'UpdateProductBody[title=$title, description=$description, pricePaise=$pricePaise, badge=$badge, active=$active, confirm=$confirm]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.pricePaise != null) {
      json[r'pricePaise'] = this.pricePaise;
    } else {
      json[r'pricePaise'] = null;
    }
    if (this.badge != null) {
      json[r'badge'] = this.badge;
    } else {
      json[r'badge'] = null;
    }
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
    if (this.confirm != null) {
      json[r'confirm'] = this.confirm;
    } else {
      json[r'confirm'] = null;
    }
    return json;
  }

  /// Returns a new [UpdateProductBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateProductBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateProductBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return UpdateProductBody(
        title: mapValueOfType<String>(json, r'title'),
        description: mapValueOfType<String>(json, r'description'),
        pricePaise: mapValueOfType<int>(json, r'pricePaise'),
        badge: mapValueOfType<String>(json, r'badge'),
        active: mapValueOfType<bool>(json, r'active'),
        confirm: mapValueOfType<String>(json, r'confirm'),
      );
    }
    return null;
  }

  static List<UpdateProductBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateProductBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateProductBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateProductBody> mapFromJson(dynamic json) {
    final map = <String, UpdateProductBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateProductBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateProductBody-objects as value to a dart map
  static Map<String, List<UpdateProductBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateProductBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateProductBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

