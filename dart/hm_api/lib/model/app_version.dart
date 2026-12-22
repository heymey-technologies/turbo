//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AppVersion {
  /// Returns a new [AppVersion] instance.
  AppVersion({
    required this.platform,
    required this.channel,
    required this.latestVersion,
    required this.latestBuild,
    required this.softUpdate,
    required this.minBuild,
    required this.publishedAt,
    required this.minVersion,
    required this.releaseNotes,
    required this.downloadUrl,
    this.flags,
  });

  AppVersionPlatformEnum platform;

  AppVersionChannelEnum channel;

  String latestVersion;

  /// Minimum value: 0
  int latestBuild;

  bool softUpdate;

  /// Minimum value: 0
  int minBuild;

  DateTime? publishedAt;

  String minVersion;

  String releaseNotes;

  String downloadUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  AppVersionFlags? flags;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AppVersion &&
    other.platform == platform &&
    other.channel == channel &&
    other.latestVersion == latestVersion &&
    other.latestBuild == latestBuild &&
    other.softUpdate == softUpdate &&
    other.minBuild == minBuild &&
    other.publishedAt == publishedAt &&
    other.minVersion == minVersion &&
    other.releaseNotes == releaseNotes &&
    other.downloadUrl == downloadUrl &&
    other.flags == flags;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (platform.hashCode) +
    (channel.hashCode) +
    (latestVersion.hashCode) +
    (latestBuild.hashCode) +
    (softUpdate.hashCode) +
    (minBuild.hashCode) +
    (publishedAt == null ? 0 : publishedAt!.hashCode) +
    (minVersion.hashCode) +
    (releaseNotes.hashCode) +
    (downloadUrl.hashCode) +
    (flags == null ? 0 : flags!.hashCode);

  @override
  String toString() => 'AppVersion[platform=$platform, channel=$channel, latestVersion=$latestVersion, latestBuild=$latestBuild, softUpdate=$softUpdate, minBuild=$minBuild, publishedAt=$publishedAt, minVersion=$minVersion, releaseNotes=$releaseNotes, downloadUrl=$downloadUrl, flags=$flags]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'platform'] = this.platform;
      json[r'channel'] = this.channel;
      json[r'latestVersion'] = this.latestVersion;
      json[r'latestBuild'] = this.latestBuild;
      json[r'softUpdate'] = this.softUpdate;
      json[r'minBuild'] = this.minBuild;
    if (this.publishedAt != null) {
      json[r'publishedAt'] = this.publishedAt!.toUtc().toIso8601String();
    } else {
      json[r'publishedAt'] = null;
    }
      json[r'minVersion'] = this.minVersion;
      json[r'releaseNotes'] = this.releaseNotes;
      json[r'downloadUrl'] = this.downloadUrl;
    if (this.flags != null) {
      json[r'flags'] = this.flags;
    } else {
      json[r'flags'] = null;
    }
    return json;
  }

  /// Returns a new [AppVersion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AppVersion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AppVersion[$key]" is missing from JSON.');
        });
        assert(json[r'platform'] != null, 'Required key "AppVersion[platform]" has a null value in JSON.');
        assert(json[r'channel'] != null, 'Required key "AppVersion[channel]" has a null value in JSON.');
        assert(json[r'latestVersion'] != null, 'Required key "AppVersion[latestVersion]" has a null value in JSON.');
        assert(json[r'latestBuild'] != null, 'Required key "AppVersion[latestBuild]" has a null value in JSON.');
        assert(json[r'softUpdate'] != null, 'Required key "AppVersion[softUpdate]" has a null value in JSON.');
        assert(json[r'minBuild'] != null, 'Required key "AppVersion[minBuild]" has a null value in JSON.');
        assert(json[r'minVersion'] != null, 'Required key "AppVersion[minVersion]" has a null value in JSON.');
        assert(json[r'releaseNotes'] != null, 'Required key "AppVersion[releaseNotes]" has a null value in JSON.');
        assert(json[r'downloadUrl'] != null, 'Required key "AppVersion[downloadUrl]" has a null value in JSON.');
        return true;
      }());

      return AppVersion(
        platform: AppVersionPlatformEnum.fromJson(json[r'platform'])!,
        channel: AppVersionChannelEnum.fromJson(json[r'channel'])!,
        latestVersion: mapValueOfType<String>(json, r'latestVersion')!,
        latestBuild: mapValueOfType<int>(json, r'latestBuild')!,
        softUpdate: mapValueOfType<bool>(json, r'softUpdate')!,
        minBuild: mapValueOfType<int>(json, r'minBuild')!,
        publishedAt: mapDateTime(json, r'publishedAt', r''),
        minVersion: mapValueOfType<String>(json, r'minVersion')!,
        releaseNotes: mapValueOfType<String>(json, r'releaseNotes')!,
        downloadUrl: mapValueOfType<String>(json, r'downloadUrl')!,
        flags: AppVersionFlags.fromJson(json[r'flags']),
      );
    }
    return null;
  }

  static List<AppVersion> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppVersion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AppVersion> mapFromJson(dynamic json) {
    final map = <String, AppVersion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AppVersion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AppVersion-objects as value to a dart map
  static Map<String, List<AppVersion>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AppVersion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AppVersion.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'platform',
    'channel',
    'latestVersion',
    'latestBuild',
    'softUpdate',
    'minBuild',
    'publishedAt',
    'minVersion',
    'releaseNotes',
    'downloadUrl',
  };
}


class AppVersionPlatformEnum {
  /// Instantiate a new enum with the provided [value].
  const AppVersionPlatformEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const android = AppVersionPlatformEnum._(r'android');
  static const ios = AppVersionPlatformEnum._(r'ios');
  static const web = AppVersionPlatformEnum._(r'web');

  /// List of all possible values in this [enum][AppVersionPlatformEnum].
  static const values = <AppVersionPlatformEnum>[
    android,
    ios,
    web,
  ];

  static AppVersionPlatformEnum? fromJson(dynamic value) => AppVersionPlatformEnumTypeTransformer().decode(value);

  static List<AppVersionPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppVersionPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersionPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AppVersionPlatformEnum] to String,
/// and [decode] dynamic data back to [AppVersionPlatformEnum].
class AppVersionPlatformEnumTypeTransformer {
  factory AppVersionPlatformEnumTypeTransformer() => _instance ??= const AppVersionPlatformEnumTypeTransformer._();

  const AppVersionPlatformEnumTypeTransformer._();

  String encode(AppVersionPlatformEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AppVersionPlatformEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AppVersionPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'android': return AppVersionPlatformEnum.android;
        case r'ios': return AppVersionPlatformEnum.ios;
        case r'web': return AppVersionPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AppVersionPlatformEnumTypeTransformer] instance.
  static AppVersionPlatformEnumTypeTransformer? _instance;
}



class AppVersionChannelEnum {
  /// Instantiate a new enum with the provided [value].
  const AppVersionChannelEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sideload = AppVersionChannelEnum._(r'sideload');
  static const play = AppVersionChannelEnum._(r'play');

  /// List of all possible values in this [enum][AppVersionChannelEnum].
  static const values = <AppVersionChannelEnum>[
    sideload,
    play,
  ];

  static AppVersionChannelEnum? fromJson(dynamic value) => AppVersionChannelEnumTypeTransformer().decode(value);

  static List<AppVersionChannelEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppVersionChannelEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppVersionChannelEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AppVersionChannelEnum] to String,
/// and [decode] dynamic data back to [AppVersionChannelEnum].
class AppVersionChannelEnumTypeTransformer {
  factory AppVersionChannelEnumTypeTransformer() => _instance ??= const AppVersionChannelEnumTypeTransformer._();

  const AppVersionChannelEnumTypeTransformer._();

  String encode(AppVersionChannelEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AppVersionChannelEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AppVersionChannelEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sideload': return AppVersionChannelEnum.sideload;
        case r'play': return AppVersionChannelEnum.play;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AppVersionChannelEnumTypeTransformer] instance.
  static AppVersionChannelEnumTypeTransformer? _instance;
}


