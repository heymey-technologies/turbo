//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QueryParam {
  const QueryParam(this.name, this.value);

  final String name;
  final String value;

  @override
  String toString() => '${Uri.encodeQueryComponent(name)}=${Uri.encodeQueryComponent(value)}';
}

// Ported from the Java version.
Iterable<QueryParam> _queryParams(String collectionFormat, String name, dynamic value,) {
  // Assertions to run in debug mode only.
  assert(name.isNotEmpty, 'Parameter cannot be an empty string.');

  final params = <QueryParam>[];

  if (value is List) {
    if (collectionFormat == 'multi') {
      return value.map((dynamic v) => QueryParam(name, parameterToString(v)),);
    }

    // Default collection format is 'csv'.
    if (collectionFormat.isEmpty) {
      collectionFormat = 'csv'; // ignore: parameter_assignments
    }

    final delimiter = _delimiters[collectionFormat] ?? ',';

    params.add(QueryParam(name, value.map<dynamic>(parameterToString).join(delimiter),));
  } else if (value != null) {
    params.add(QueryParam(name, parameterToString(value)));
  }

  return params;
}

/// Format the given parameter object into a [String].
String parameterToString(dynamic value) {
  if (value == null) {
    return '';
  }
  if (value is DateTime) {
    return value.toUtc().toIso8601String();
  }
  if (value is AlertKind) {
    return AlertKindTypeTransformer().encode(value).toString();
  }
  if (value is AutomationKind) {
    return AutomationKindTypeTransformer().encode(value).toString();
  }
  if (value is BulkQuestionAction) {
    return BulkQuestionActionTypeTransformer().encode(value).toString();
  }
  if (value is CheckKind) {
    return CheckKindTypeTransformer().encode(value).toString();
  }
  if (value is ClientKind) {
    return ClientKindTypeTransformer().encode(value).toString();
  }
  if (value is Community) {
    return CommunityTypeTransformer().encode(value).toString();
  }
  if (value is ConsentPurpose) {
    return ConsentPurposeTypeTransformer().encode(value).toString();
  }
  if (value is ContentBulkKind) {
    return ContentBulkKindTypeTransformer().encode(value).toString();
  }
  if (value is ContentLanguage) {
    return ContentLanguageTypeTransformer().encode(value).toString();
  }
  if (value is CosmeticKind) {
    return CosmeticKindTypeTransformer().encode(value).toString();
  }
  if (value is CosmeticRarity) {
    return CosmeticRarityTypeTransformer().encode(value).toString();
  }
  if (value is CosmeticUnlockRule) {
    return CosmeticUnlockRuleTypeTransformer().encode(value).toString();
  }
  if (value is CurrentAffairsCategory) {
    return CurrentAffairsCategoryTypeTransformer().encode(value).toString();
  }
  if (value is CurrentAffairsStatus) {
    return CurrentAffairsStatusTypeTransformer().encode(value).toString();
  }
  if (value is DeskQuestionStatus) {
    return DeskQuestionStatusTypeTransformer().encode(value).toString();
  }
  if (value is DistractingCategory) {
    return DistractingCategoryTypeTransformer().encode(value).toString();
  }
  if (value is District) {
    return DistrictTypeTransformer().encode(value).toString();
  }
  if (value is ExamChangeStatus) {
    return ExamChangeStatusTypeTransformer().encode(value).toString();
  }
  if (value is FollowState) {
    return FollowStateTypeTransformer().encode(value).toString();
  }
  if (value is InstitutionInviteRole) {
    return InstitutionInviteRoleTypeTransformer().encode(value).toString();
  }
  if (value is InstitutionInviteStatus) {
    return InstitutionInviteStatusTypeTransformer().encode(value).toString();
  }
  if (value is InstitutionOnboardingStatus) {
    return InstitutionOnboardingStatusTypeTransformer().encode(value).toString();
  }
  if (value is InstitutionStatus) {
    return InstitutionStatusTypeTransformer().encode(value).toString();
  }
  if (value is InstitutionType) {
    return InstitutionTypeTypeTransformer().encode(value).toString();
  }
  if (value is InviteStatus) {
    return InviteStatusTypeTransformer().encode(value).toString();
  }
  if (value is MockKind) {
    return MockKindTypeTransformer().encode(value).toString();
  }
  if (value is MockMode) {
    return MockModeTypeTransformer().encode(value).toString();
  }
  if (value is ModAction) {
    return ModActionTypeTransformer().encode(value).toString();
  }
  if (value is NextActionKind) {
    return NextActionKindTypeTransformer().encode(value).toString();
  }
  if (value is OtpPurpose) {
    return OtpPurposeTypeTransformer().encode(value).toString();
  }
  if (value is PaperQuestionKind) {
    return PaperQuestionKindTypeTransformer().encode(value).toString();
  }
  if (value is PaperQuestionStatus) {
    return PaperQuestionStatusTypeTransformer().encode(value).toString();
  }
  if (value is PaperReviewState) {
    return PaperReviewStateTypeTransformer().encode(value).toString();
  }
  if (value is PaperType) {
    return PaperTypeTypeTransformer().encode(value).toString();
  }
  if (value is PlanItemKind) {
    return PlanItemKindTypeTransformer().encode(value).toString();
  }
  if (value is PlanItemStatus) {
    return PlanItemStatusTypeTransformer().encode(value).toString();
  }
  if (value is PracticeMode) {
    return PracticeModeTypeTransformer().encode(value).toString();
  }
  if (value is Qualification) {
    return QualificationTypeTransformer().encode(value).toString();
  }
  if (value is QuestionKind) {
    return QuestionKindTypeTransformer().encode(value).toString();
  }
  if (value is ReactionType) {
    return ReactionTypeTypeTransformer().encode(value).toString();
  }
  if (value is ReadinessLabel) {
    return ReadinessLabelTypeTransformer().encode(value).toString();
  }
  if (value is RefundReason) {
    return RefundReasonTypeTransformer().encode(value).toString();
  }
  if (value is ReportStatus) {
    return ReportStatusTypeTransformer().encode(value).toString();
  }
  if (value is ReviewDecision) {
    return ReviewDecisionTypeTransformer().encode(value).toString();
  }
  if (value is ReviewKind) {
    return ReviewKindTypeTransformer().encode(value).toString();
  }
  if (value is Role) {
    return RoleTypeTransformer().encode(value).toString();
  }
  if (value is RoomSignalKind) {
    return RoomSignalKindTypeTransformer().encode(value).toString();
  }
  if (value is SeatPlanStatus) {
    return SeatPlanStatusTypeTransformer().encode(value).toString();
  }
  if (value is SpecialCategory) {
    return SpecialCategoryTypeTransformer().encode(value).toString();
  }
  if (value is StaffRole) {
    return StaffRoleTypeTransformer().encode(value).toString();
  }
  if (value is StretchPhase) {
    return StretchPhaseTypeTransformer().encode(value).toString();
  }
  if (value is StudioSourceKind) {
    return StudioSourceKindTypeTransformer().encode(value).toString();
  }
  if (value is TicketCategory) {
    return TicketCategoryTypeTransformer().encode(value).toString();
  }
  if (value is TicketPriority) {
    return TicketPriorityTypeTransformer().encode(value).toString();
  }
  if (value is TicketStatus) {
    return TicketStatusTypeTransformer().encode(value).toString();
  }
  if (value is TopicLevel) {
    return TopicLevelTypeTransformer().encode(value).toString();
  }
  if (value is TrophyTier) {
    return TrophyTierTypeTransformer().encode(value).toString();
  }
  return value.toString();
}

/// Returns the decoded body as UTF-8 if the given headers indicate an 'application/json'
/// content type. Otherwise, returns the decoded body as decoded by dart:http package.
Future<String> _decodeBodyBytes(Response response) async {
  final contentType = response.headers['content-type'];
  return contentType != null && contentType.toLowerCase().startsWith('application/json')
    ? response.bodyBytes.isEmpty ? '' : utf8.decode(response.bodyBytes)
    : response.body;
}

/// Returns a valid [T] value found at the specified Map [key], null otherwise.
T? mapValueOfType<T>(dynamic map, String key) {
  final dynamic value = map is Map ? map[key] : null;
  if (T == double && value is int) {
    return value.toDouble() as T;
  }
  return value is T ? value : null;
}

/// Returns a valid Map<K, V> found at the specified Map [key], null otherwise.
Map<K, V>? mapCastOfType<K, V>(dynamic map, String key) {
  final dynamic value = map is Map ? map[key] : null;
  return value is Map ? value.cast<K, V>() : null;
}

/// Returns a valid [DateTime] found at the specified Map [key], null otherwise.
DateTime? mapDateTime(dynamic map, String key, [String? pattern]) {
  final dynamic value = map is Map ? map[key] : null;
  if (value != null) {
    int? millis;
    if (value is int) {
      millis = value;
    } else if (value is String) {
      if (_isEpochMarker(pattern)) {
        millis = int.tryParse(value);
      } else {
        return DateTime.tryParse(value);
      }
    }
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
    }
  }
  return null;
}
