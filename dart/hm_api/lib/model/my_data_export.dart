//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyDataExport {
  /// Returns a new [MyDataExport] instance.
  MyDataExport({
    required this.generatedAt,
    this.account = const {},
    this.settings = const {},
    this.progress = const {},
    this.content = const {},
    this.engagement = const {},
  });

  DateTime generatedAt;

  Map<String, Object> account;

  Map<String, Object> settings;

  Map<String, Object> progress;

  Map<String, Object> content;

  Map<String, Object> engagement;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyDataExport &&
    other.generatedAt == generatedAt &&
    _deepEquality.equals(other.account, account) &&
    _deepEquality.equals(other.settings, settings) &&
    _deepEquality.equals(other.progress, progress) &&
    _deepEquality.equals(other.content, content) &&
    _deepEquality.equals(other.engagement, engagement);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (generatedAt.hashCode) +
    (account.hashCode) +
    (settings.hashCode) +
    (progress.hashCode) +
    (content.hashCode) +
    (engagement.hashCode);

  @override
  String toString() => 'MyDataExport[generatedAt=$generatedAt, account=$account, settings=$settings, progress=$progress, content=$content, engagement=$engagement]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'generatedAt'] = this.generatedAt.toUtc().toIso8601String();
      json[r'account'] = this.account;
      json[r'settings'] = this.settings;
      json[r'progress'] = this.progress;
      json[r'content'] = this.content;
      json[r'engagement'] = this.engagement;
    return json;
  }

  /// Returns a new [MyDataExport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyDataExport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyDataExport[$key]" is missing from JSON.');
        });
        assert(json[r'generatedAt'] != null, 'Required key "MyDataExport[generatedAt]" has a null value in JSON.');
        assert(json[r'account'] != null, 'Required key "MyDataExport[account]" has a null value in JSON.');
        assert(json[r'settings'] != null, 'Required key "MyDataExport[settings]" has a null value in JSON.');
        assert(json[r'progress'] != null, 'Required key "MyDataExport[progress]" has a null value in JSON.');
        assert(json[r'content'] != null, 'Required key "MyDataExport[content]" has a null value in JSON.');
        assert(json[r'engagement'] != null, 'Required key "MyDataExport[engagement]" has a null value in JSON.');
        return true;
      }());

      return MyDataExport(
        generatedAt: mapDateTime(json, r'generatedAt', r'')!,
        account: mapCastOfType<String, Object>(json, r'account')!,
        settings: mapCastOfType<String, Object>(json, r'settings')!,
        progress: mapCastOfType<String, Object>(json, r'progress')!,
        content: mapCastOfType<String, Object>(json, r'content')!,
        engagement: mapCastOfType<String, Object>(json, r'engagement')!,
      );
    }
    return null;
  }

  static List<MyDataExport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyDataExport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyDataExport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyDataExport> mapFromJson(dynamic json) {
    final map = <String, MyDataExport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyDataExport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyDataExport-objects as value to a dart map
  static Map<String, List<MyDataExport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyDataExport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyDataExport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'generatedAt',
    'account',
    'settings',
    'progress',
    'content',
    'engagement',
  };
}

