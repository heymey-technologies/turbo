//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ApiClient {
  ApiClient({this.basePath = 'https://api.heymey.app', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType,
  ) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = StreamedRequest(method, uri);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          // ignore: avoid_types_on_closure_parameters
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = MultipartRequest(method, uri);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      switch(method) {
        case 'POST': return await _client.post(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'PUT': return await _client.put(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'DELETE': return await _client.delete(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'PATCH': return await _client.patch(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'HEAD': return await _client.head(uri, headers: nullableHeaderParams,);
        case 'GET': return await _client.get(uri, headers: nullableHeaderParams,);
      }
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }

    throw ApiException(
      HttpStatus.badRequest,
      'Invalid HTTP operation: $method $path',
    );
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    // ignore: deprecated_member_use_from_same_package
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'AccuracyPoint':
          return AccuracyPoint.fromJson(value);
        case 'AddInstitutionAdminBody':
          return AddInstitutionAdminBody.fromJson(value);
        case 'AddSquadMembersBody':
          return AddSquadMembersBody.fromJson(value);
        case 'AddSquadMembersResult':
          return AddSquadMembersResult.fromJson(value);
        case 'AddSquadMembersResultSkippedInner':
          return AddSquadMembersResultSkippedInner.fromJson(value);
        case 'AddTaskBody':
          return AddTaskBody.fromJson(value);
        case 'AiUsageOverview':
          return AiUsageOverview.fromJson(value);
        case 'AiUsageOverviewBreakersInner':
          return AiUsageOverviewBreakersInner.fromJson(value);
        case 'AiUsageOverviewBudgetAlerts':
          return AiUsageOverviewBudgetAlerts.fromJson(value);
        case 'AiUsageOverviewBudgetAlertsReachedInner':
          return AiUsageOverviewBudgetAlertsReachedInner.fromJson(value);
        case 'AiUsageOverviewByFeatureInner':
          return AiUsageOverviewByFeatureInner.fromJson(value);
        case 'AiUsageOverviewSpend':
          return AiUsageOverviewSpend.fromJson(value);
        case 'AiUsageOverviewSpendDay':
          return AiUsageOverviewSpendDay.fromJson(value);
        case 'AiUsageOverviewTopConsumers':
          return AiUsageOverviewTopConsumers.fromJson(value);
        case 'AiUsageOverviewTopConsumersRowsInner':
          return AiUsageOverviewTopConsumersRowsInner.fromJson(value);
        case 'AlertDraft':
          return AlertDraft.fromJson(value);
        case 'AlertDraftBody':
          return AlertDraftBody.fromJson(value);
        case 'AlertDraftDecided':
          return AlertDraftDecided.fromJson(value);
        case 'AlertDrafts':
          return AlertDrafts.fromJson(value);
        case 'AlertKind':
          return AlertKindTypeTransformer().decode(value);
        case 'AlertSettings':
          return AlertSettings.fromJson(value);
        case 'AlertSettingsQuietHours':
          return AlertSettingsQuietHours.fromJson(value);
        case 'AnalyticsConsent':
          return AnalyticsConsent.fromJson(value);
        case 'AnalyticsEventsAck':
          return AnalyticsEventsAck.fromJson(value);
        case 'AnalyticsEventsBody':
          return AnalyticsEventsBody.fromJson(value);
        case 'AnalyticsEventsBodyEventsInner':
          return AnalyticsEventsBodyEventsInner.fromJson(value);
        case 'AnswerInput':
          return AnswerInput.fromJson(value);
        case 'AppVersion':
          return AppVersion.fromJson(value);
        case 'AppVersionFlags':
          return AppVersionFlags.fromJson(value);
        case 'AppealBody':
          return AppealBody.fromJson(value);
        case 'ApproveExamChangeBody':
          return ApproveExamChangeBody.fromJson(value);
        case 'ApproveExamChangeBodyNewStageDate':
          return ApproveExamChangeBodyNewStageDate.fromJson(value);
        case 'ArtworkTicket':
          return ArtworkTicket.fromJson(value);
        case 'ArtworkTicketBody':
          return ArtworkTicketBody.fromJson(value);
        case 'AskDoubtBody':
          return AskDoubtBody.fromJson(value);
        case 'AskDoubtResult':
          return AskDoubtResult.fromJson(value);
        case 'AuditEntryView':
          return AuditEntryView.fromJson(value);
        case 'AuditExport':
          return AuditExport.fromJson(value);
        case 'AuditPage':
          return AuditPage.fromJson(value);
        case 'AutomationKind':
          return AutomationKindTypeTransformer().decode(value);
        case 'AutopayView':
          return AutopayView.fromJson(value);
        case 'BadgesSeenBody':
          return BadgesSeenBody.fromJson(value);
        case 'BatchProgress':
          return BatchProgress.fromJson(value);
        case 'BatchProgressExport':
          return BatchProgressExport.fromJson(value);
        case 'BatchProgressRow':
          return BatchProgressRow.fromJson(value);
        case 'BoostOffer':
          return BoostOffer.fromJson(value);
        case 'BoostStatus':
          return BoostStatus.fromJson(value);
        case 'BuildMocksBody':
          return BuildMocksBody.fromJson(value);
        case 'BuildMocksResult':
          return BuildMocksResult.fromJson(value);
        case 'BulkQuestionAction':
          return BulkQuestionActionTypeTransformer().decode(value);
        case 'BulkResult':
          return BulkResult.fromJson(value);
        case 'BulkResultSkippedInner':
          return BulkResultSkippedInner.fromJson(value);
        case 'CalendarFeedLink':
          return CalendarFeedLink.fromJson(value);
        case 'CalendarFeedStatus':
          return CalendarFeedStatus.fromJson(value);
        case 'ChallengeBody':
          return ChallengeBody.fromJson(value);
        case 'ChallengePatchBody':
          return ChallengePatchBody.fromJson(value);
        case 'ChallengePhase':
          return ChallengePhaseTypeTransformer().decode(value);
        case 'ChallengeStatus':
          return ChallengeStatusTypeTransformer().decode(value);
        case 'ChatImageUpload':
          return ChatImageUpload.fromJson(value);
        case 'ChatImageUploadBody':
          return ChatImageUploadBody.fromJson(value);
        case 'ChatInbox':
          return ChatInbox.fromJson(value);
        case 'ChatInboxItemsInner':
          return ChatInboxItemsInner.fromJson(value);
        case 'ChatInboxItemsInnerLast':
          return ChatInboxItemsInnerLast.fromJson(value);
        case 'ChatMessageView':
          return ChatMessageView.fromJson(value);
        case 'ChatPage':
          return ChatPage.fromJson(value);
        case 'ChatPagePinned':
          return ChatPagePinned.fromJson(value);
        case 'ChatPresence':
          return ChatPresence.fromJson(value);
        case 'ChatPresenceItemsInner':
          return ChatPresenceItemsInner.fromJson(value);
        case 'ChatPrivacy':
          return ChatPrivacy.fromJson(value);
        case 'ChatPrivacyBody':
          return ChatPrivacyBody.fromJson(value);
        case 'ChatQuote':
          return ChatQuote.fromJson(value);
        case 'ChatReactBody':
          return ChatReactBody.fromJson(value);
        case 'ChatReaction':
          return ChatReaction.fromJson(value);
        case 'ChatShareCard':
          return ChatShareCard.fromJson(value);
        case 'ChatTarget':
          return ChatTarget.fromJson(value);
        case 'CheckInResult':
          return CheckInResult.fromJson(value);
        case 'CheckInResultAwarded':
          return CheckInResultAwarded.fromJson(value);
        case 'CheckKind':
          return CheckKindTypeTransformer().decode(value);
        case 'CheckResult':
          return CheckResult.fromJson(value);
        case 'CheckoutOrder':
          return CheckoutOrder.fromJson(value);
        case 'ChestPrize':
          return ChestPrize.fromJson(value);
        case 'ChestState':
          return ChestState.fromJson(value);
        case 'ClaimReferralBody':
          return ClaimReferralBody.fromJson(value);
        case 'ClaimReferralResult':
          return ClaimReferralResult.fromJson(value);
        case 'ClientKind':
          return ClientKindTypeTransformer().decode(value);
        case 'CommentBody':
          return CommentBody.fromJson(value);
        case 'CommentLikeState':
          return CommentLikeState.fromJson(value);
        case 'CommentPage':
          return CommentPage.fromJson(value);
        case 'Community':
          return CommunityTypeTransformer().decode(value);
        case 'ConceptDrill':
          return ConceptDrill.fromJson(value);
        case 'ConceptDrillList':
          return ConceptDrillList.fromJson(value);
        case 'ConfidenceDuel':
          return ConfidenceDuel.fromJson(value);
        case 'ConsentChoicesBody':
          return ConsentChoicesBody.fromJson(value);
        case 'ConsentChoicesBodyChoicesInner':
          return ConsentChoicesBodyChoicesInner.fromJson(value);
        case 'ConsentNotice':
          return ConsentNotice.fromJson(value);
        case 'ConsentNoticePurposesInner':
          return ConsentNoticePurposesInner.fromJson(value);
        case 'ConsentPurpose':
          return ConsentPurposeTypeTransformer().decode(value);
        case 'ConsentState':
          return ConsentState.fromJson(value);
        case 'ConsentStateChoicesInner':
          return ConsentStateChoicesInner.fromJson(value);
        case 'ContentBulkKind':
          return ContentBulkKindTypeTransformer().decode(value);
        case 'ContentCoverage':
          return ContentCoverage.fromJson(value);
        case 'ContentCoverageRow':
          return ContentCoverageRow.fromJson(value);
        case 'ContentLanguage':
          return ContentLanguageTypeTransformer().decode(value);
        case 'ContentPack':
          return ContentPack.fromJson(value);
        case 'ContentPackList':
          return ContentPackList.fromJson(value);
        case 'ContentPublishBody':
          return ContentPublishBody.fromJson(value);
        case 'ContentPublishResult':
          return ContentPublishResult.fromJson(value);
        case 'CosmeticBuyResult':
          return CosmeticBuyResult.fromJson(value);
        case 'CosmeticCatalogue':
          return CosmeticCatalogue.fromJson(value);
        case 'CosmeticEquipBody':
          return CosmeticEquipBody.fromJson(value);
        case 'CosmeticEquipResult':
          return CosmeticEquipResult.fromJson(value);
        case 'CosmeticKind':
          return CosmeticKindTypeTransformer().decode(value);
        case 'CosmeticRarity':
          return CosmeticRarityTypeTransformer().decode(value);
        case 'CosmeticUnlockRule':
          return CosmeticUnlockRuleTypeTransformer().decode(value);
        case 'CosmeticView':
          return CosmeticView.fromJson(value);
        case 'CreateBatchBody':
          return CreateBatchBody.fromJson(value);
        case 'CreateGuardianRequestBody':
          return CreateGuardianRequestBody.fromJson(value);
        case 'CreateInstitutionBody':
          return CreateInstitutionBody.fromJson(value);
        case 'CreateOrderBody':
          return CreateOrderBody.fromJson(value);
        case 'CreatePostBody':
          return CreatePostBody.fromJson(value);
        case 'CreateRoomBody':
          return CreateRoomBody.fromJson(value);
        case 'CreateSeatPlanBody':
          return CreateSeatPlanBody.fromJson(value);
        case 'CreateSquadBody':
          return CreateSquadBody.fromJson(value);
        case 'CreateSubscriptionBody':
          return CreateSubscriptionBody.fromJson(value);
        case 'CurrentFocus':
          return CurrentFocus.fromJson(value);
        case 'DailySpinResult':
          return DailySpinResult.fromJson(value);
        case 'DailySpinState':
          return DailySpinState.fromJson(value);
        case 'DailySpinStateTodaysPrize':
          return DailySpinStateTodaysPrize.fromJson(value);
        case 'DeclineGuardianRequest200Response':
          return DeclineGuardianRequest200Response.fromJson(value);
        case 'DeleteAccountBody':
          return DeleteAccountBody.fromJson(value);
        case 'DeleteAccountResponse':
          return DeleteAccountResponse.fromJson(value);
        case 'DeleteMessageBody':
          return DeleteMessageBody.fromJson(value);
        case 'Deleted':
          return Deleted.fromJson(value);
        case 'DeskAutomationEntry':
          return DeskAutomationEntry.fromJson(value);
        case 'DeskAutomationList':
          return DeskAutomationList.fromJson(value);
        case 'DeskAutomationUndoBody':
          return DeskAutomationUndoBody.fromJson(value);
        case 'DeskAutomationUndoResult':
          return DeskAutomationUndoResult.fromJson(value);
        case 'DeskChallenge':
          return DeskChallenge.fromJson(value);
        case 'DeskChanges':
          return DeskChanges.fromJson(value);
        case 'DeskChangesItemsInner':
          return DeskChangesItemsInner.fromJson(value);
        case 'DeskCosmeticItem':
          return DeskCosmeticItem.fromJson(value);
        case 'DeskCosmeticPage':
          return DeskCosmeticPage.fromJson(value);
        case 'DeskDistractingApp':
          return DeskDistractingApp.fromJson(value);
        case 'DeskDistractingAppList':
          return DeskDistractingAppList.fromJson(value);
        case 'DeskFeedBulkBody':
          return DeskFeedBulkBody.fromJson(value);
        case 'DeskFeedBulkResult':
          return DeskFeedBulkResult.fromJson(value);
        case 'DeskFeedHidden':
          return DeskFeedHidden.fromJson(value);
        case 'DeskFeedHideBody':
          return DeskFeedHideBody.fromJson(value);
        case 'DeskFeedPage':
          return DeskFeedPage.fromJson(value);
        case 'DeskFeedPost':
          return DeskFeedPost.fromJson(value);
        case 'DeskGrowth':
          return DeskGrowth.fromJson(value);
        case 'DeskGrowthInsights':
          return DeskGrowthInsights.fromJson(value);
        case 'DeskGrowthSeries':
          return DeskGrowthSeries.fromJson(value);
        case 'DeskGuardianLink':
          return DeskGuardianLink.fromJson(value);
        case 'DeskGuardianRevokeBody':
          return DeskGuardianRevokeBody.fromJson(value);
        case 'DeskLessonDraft':
          return DeskLessonDraft.fromJson(value);
        case 'DeskNotice':
          return DeskNotice.fromJson(value);
        case 'DeskNoticePage':
          return DeskNoticePage.fromJson(value);
        case 'DeskNoticeRead':
          return DeskNoticeRead.fromJson(value);
        case 'DeskNoticeReadBody':
          return DeskNoticeReadBody.fromJson(value);
        case 'DeskPaperAddBody':
          return DeskPaperAddBody.fromJson(value);
        case 'DeskPaperAddResult':
          return DeskPaperAddResult.fromJson(value);
        case 'DeskPaperAssignBody':
          return DeskPaperAssignBody.fromJson(value);
        case 'DeskPaperAssignResult':
          return DeskPaperAssignResult.fromJson(value);
        case 'DeskPaperAutoApproveBody':
          return DeskPaperAutoApproveBody.fromJson(value);
        case 'DeskPaperAutoApproveResult':
          return DeskPaperAutoApproveResult.fromJson(value);
        case 'DeskPaperAutoApproveResultFailedInner':
          return DeskPaperAutoApproveResultFailedInner.fromJson(value);
        case 'DeskPaperBulkBody':
          return DeskPaperBulkBody.fromJson(value);
        case 'DeskPaperBulkBodyFilter':
          return DeskPaperBulkBodyFilter.fromJson(value);
        case 'DeskPaperBulkFilter':
          return DeskPaperBulkFilter.fromJson(value);
        case 'DeskPaperBulkResult':
          return DeskPaperBulkResult.fromJson(value);
        case 'DeskPaperCoverage':
          return DeskPaperCoverage.fromJson(value);
        case 'DeskPaperCoverageRow':
          return DeskPaperCoverageRow.fromJson(value);
        case 'DeskPaperCoverageRowSourcesInner':
          return DeskPaperCoverageRowSourcesInner.fromJson(value);
        case 'DeskPaperCoverageTotals':
          return DeskPaperCoverageTotals.fromJson(value);
        case 'DeskPaperList':
          return DeskPaperList.fromJson(value);
        case 'DeskPaperListCounts':
          return DeskPaperListCounts.fromJson(value);
        case 'DeskPaperListFacets':
          return DeskPaperListFacets.fromJson(value);
        case 'DeskPaperListFacetsExamCodesInner':
          return DeskPaperListFacetsExamCodesInner.fromJson(value);
        case 'DeskPaperQuestion':
          return DeskPaperQuestion.fromJson(value);
        case 'DeskPaperQuestionDecision':
          return DeskPaperQuestionDecision.fromJson(value);
        case 'DeskPaperQuestionList':
          return DeskPaperQuestionList.fromJson(value);
        case 'DeskPaperQuestionListCounts':
          return DeskPaperQuestionListCounts.fromJson(value);
        case 'DeskPaperQuestionPatch':
          return DeskPaperQuestionPatch.fromJson(value);
        case 'DeskPaperReview':
          return DeskPaperReview.fromJson(value);
        case 'DeskPaperReviewDuplicate':
          return DeskPaperReviewDuplicate.fromJson(value);
        case 'DeskPaperReviewOther':
          return DeskPaperReviewOther.fromJson(value);
        case 'DeskPaperReviewPaper':
          return DeskPaperReviewPaper.fromJson(value);
        case 'DeskPaperReviewPaperStages':
          return DeskPaperReviewPaperStages.fromJson(value);
        case 'DeskPaperReviewTopic':
          return DeskPaperReviewTopic.fromJson(value);
        case 'DeskPaperSource':
          return DeskPaperSource.fromJson(value);
        case 'DeskPaperSourceEnableBody':
          return DeskPaperSourceEnableBody.fromJson(value);
        case 'DeskPaperSourceEnableResult':
          return DeskPaperSourceEnableResult.fromJson(value);
        case 'DeskPaperSourceList':
          return DeskPaperSourceList.fromJson(value);
        case 'DeskPaperSourceRunResult':
          return DeskPaperSourceRunResult.fromJson(value);
        case 'DeskPaperTopicBody':
          return DeskPaperTopicBody.fromJson(value);
        case 'DeskPaperTopicResult':
          return DeskPaperTopicResult.fromJson(value);
        case 'DeskPayment':
          return DeskPayment.fromJson(value);
        case 'DeskPaymentList':
          return DeskPaymentList.fromJson(value);
        case 'DeskPaymentListTotals':
          return DeskPaymentListTotals.fromJson(value);
        case 'DeskProduct':
          return DeskProduct.fromJson(value);
        case 'DeskProductList':
          return DeskProductList.fromJson(value);
        case 'DeskQuestionBulkBody':
          return DeskQuestionBulkBody.fromJson(value);
        case 'DeskQuestionBulkBodyFilter':
          return DeskQuestionBulkBodyFilter.fromJson(value);
        case 'DeskQuestionPage':
          return DeskQuestionPage.fromJson(value);
        case 'DeskQuestionRow':
          return DeskQuestionRow.fromJson(value);
        case 'DeskQuestionStatus':
          return DeskQuestionStatusTypeTransformer().decode(value);
        case 'DeskReplyBody':
          return DeskReplyBody.fromJson(value);
        case 'DeskSubject':
          return DeskSubject.fromJson(value);
        case 'DeskSubjectCreate':
          return DeskSubjectCreate.fromJson(value);
        case 'DeskSubjectPatch':
          return DeskSubjectPatch.fromJson(value);
        case 'DeskSyllabus':
          return DeskSyllabus.fromJson(value);
        case 'DeskSyllabusSubject':
          return DeskSyllabusSubject.fromJson(value);
        case 'DeskSyllabusTopic':
          return DeskSyllabusTopic.fromJson(value);
        case 'DeskTicket':
          return DeskTicket.fromJson(value);
        case 'DeskTicketUser':
          return DeskTicketUser.fromJson(value);
        case 'DeskTopicCreate':
          return DeskTopicCreate.fromJson(value);
        case 'DeskTopicPatch':
          return DeskTopicPatch.fromJson(value);
        case 'DeskTotpEnrollBody':
          return DeskTotpEnrollBody.fromJson(value);
        case 'DeskTotpEnrollResponse':
          return DeskTotpEnrollResponse.fromJson(value);
        case 'DeskTotpVerifyBody':
          return DeskTotpVerifyBody.fromJson(value);
        case 'DeskTourSeenBody':
          return DeskTourSeenBody.fromJson(value);
        case 'DeskToursSeen':
          return DeskToursSeen.fromJson(value);
        case 'DeskTrack':
          return DeskTrack.fromJson(value);
        case 'DeskTrackList':
          return DeskTrackList.fromJson(value);
        case 'DeskTrackListCounts':
          return DeskTrackListCounts.fromJson(value);
        case 'DeskTrackPatch':
          return DeskTrackPatch.fromJson(value);
        case 'DeskUnplacedList':
          return DeskUnplacedList.fromJson(value);
        case 'DeskUnplacedPaper':
          return DeskUnplacedPaper.fromJson(value);
        case 'DeskUnread':
          return DeskUnread.fromJson(value);
        case 'DeskUserDetail':
          return DeskUserDetail.fromJson(value);
        case 'DeskUserDetailActivity':
          return DeskUserDetailActivity.fromJson(value);
        case 'DeskUserDetailActivityLamps':
          return DeskUserDetailActivityLamps.fromJson(value);
        case 'DeskUserDetailActivityMocks':
          return DeskUserDetailActivityMocks.fromJson(value);
        case 'DeskUserDetailActivityMocksRecentInner':
          return DeskUserDetailActivityMocksRecentInner.fromJson(value);
        case 'DeskUserDetailActivityPractice':
          return DeskUserDetailActivityPractice.fromJson(value);
        case 'DeskUserDetailActivityStudyDaysInner':
          return DeskUserDetailActivityStudyDaysInner.fromJson(value);
        case 'DeskUserDetailActivityTimelineInner':
          return DeskUserDetailActivityTimelineInner.fromJson(value);
        case 'DeskUserDetailProfile':
          return DeskUserDetailProfile.fromJson(value);
        case 'DeskUserDetailSquadsInner':
          return DeskUserDetailSquadsInner.fromJson(value);
        case 'DeskUserDetailTickets':
          return DeskUserDetailTickets.fromJson(value);
        case 'DeskUserDetailTracksInner':
          return DeskUserDetailTracksInner.fromJson(value);
        case 'DeskUserDetailTracksInnerReadiness':
          return DeskUserDetailTracksInnerReadiness.fromJson(value);
        case 'DeskUserPage':
          return DeskUserPage.fromJson(value);
        case 'DeskUserRevealBody':
          return DeskUserRevealBody.fromJson(value);
        case 'DeskUserRevealedEmail':
          return DeskUserRevealedEmail.fromJson(value);
        case 'DeskUserRow':
          return DeskUserRow.fromJson(value);
        case 'DirectChatInbox':
          return DirectChatInbox.fromJson(value);
        case 'DirectChatItem':
          return DirectChatItem.fromJson(value);
        case 'DirectChatItemLast':
          return DirectChatItemLast.fromJson(value);
        case 'DirectChatSettings':
          return DirectChatSettings.fromJson(value);
        case 'DirectChatSettingsBody':
          return DirectChatSettingsBody.fromJson(value);
        case 'DirectChatSummary':
          return DirectChatSummary.fromJson(value);
        case 'DirectMessageView':
          return DirectMessageView.fromJson(value);
        case 'DirectMessages':
          return DirectMessages.fromJson(value);
        case 'DirectMessagesPerson':
          return DirectMessagesPerson.fromJson(value);
        case 'DirectMessagesPinned':
          return DirectMessagesPinned.fromJson(value);
        case 'DirectPinBody':
          return DirectPinBody.fromJson(value);
        case 'DirectPresence':
          return DirectPresence.fromJson(value);
        case 'DirectQuote':
          return DirectQuote.fromJson(value);
        case 'DistractingApp':
          return DistractingApp.fromJson(value);
        case 'DistractingAppList':
          return DistractingAppList.fromJson(value);
        case 'DistractingAppRemoved':
          return DistractingAppRemoved.fromJson(value);
        case 'DistractingCategory':
          return DistractingCategoryTypeTransformer().decode(value);
        case 'District':
          return DistrictTypeTransformer().decode(value);
        case 'DoubtAllowance':
          return DoubtAllowance.fromJson(value);
        case 'DuelAnswerResult':
          return DuelAnswerResult.fromJson(value);
        case 'DuelResult':
          return DuelResult.fromJson(value);
        case 'DuelRules':
          return DuelRules.fromJson(value);
        case 'DuelScoringRow':
          return DuelScoringRow.fromJson(value);
        case 'EarnedMilestone':
          return EarnedMilestone.fromJson(value);
        case 'EarnedTrophy':
          return EarnedTrophy.fromJson(value);
        case 'EditPostBody':
          return EditPostBody.fromJson(value);
        case 'EligibilityCheckBody':
          return EligibilityCheckBody.fromJson(value);
        case 'EligibilityReason':
          return EligibilityReason.fromJson(value);
        case 'EligibilityResult':
          return EligibilityResult.fromJson(value);
        case 'EmailUsage':
          return EmailUsage.fromJson(value);
        case 'EmailUsageAbuse':
          return EmailUsageAbuse.fromJson(value);
        case 'EmailUsageAbuseBudget':
          return EmailUsageAbuseBudget.fromJson(value);
        case 'EmailUsageAbuseRefusedByReasonInner':
          return EmailUsageAbuseRefusedByReasonInner.fromJson(value);
        case 'EmailUsageFailuresInner':
          return EmailUsageFailuresInner.fromJson(value);
        case 'EmailUsageProvidersInner':
          return EmailUsageProvidersInner.fromJson(value);
        case 'EmailUsageProvidersInnerByPurposeInner':
          return EmailUsageProvidersInnerByPurposeInner.fromJson(value);
        case 'EmailUsageProvidersInnerDaysInner':
          return EmailUsageProvidersInnerDaysInner.fromJson(value);
        case 'EmailUsageProvidersInnerToday':
          return EmailUsageProvidersInnerToday.fromJson(value);
        case 'EmailUsageRecording':
          return EmailUsageRecording.fromJson(value);
        case 'ErrorEnvelope':
          return ErrorEnvelope.fromJson(value);
        case 'ErrorEnvelopeError':
          return ErrorEnvelopeError.fromJson(value);
        case 'ExamAlert':
          return ExamAlert.fromJson(value);
        case 'ExamAlertPage':
          return ExamAlertPage.fromJson(value);
        case 'ExamAttemptCycle':
          return ExamAttemptCycle.fromJson(value);
        case 'ExamAttemptCycleStageDatesInner':
          return ExamAttemptCycleStageDatesInner.fromJson(value);
        case 'ExamChange':
          return ExamChange.fromJson(value);
        case 'ExamChangePage':
          return ExamChangePage.fromJson(value);
        case 'ExamChangeStatus':
          return ExamChangeStatusTypeTransformer().decode(value);
        case 'ExamDetail':
          return ExamDetail.fromJson(value);
        case 'ExamDetailAllOfPattern':
          return ExamDetailAllOfPattern.fromJson(value);
        case 'ExamEligibility':
          return ExamEligibility.fromJson(value);
        case 'ExamEligibilityAgeLimit':
          return ExamEligibilityAgeLimit.fromJson(value);
        case 'ExamList':
          return ExamList.fromJson(value);
        case 'ExamPaper':
          return ExamPaper.fromJson(value);
        case 'ExamStage':
          return ExamStage.fromJson(value);
        case 'ExamStructure':
          return ExamStructure.fromJson(value);
        case 'ExamStructureFamily':
          return ExamStructureFamily.fromJson(value);
        case 'ExamSummary':
          return ExamSummary.fromJson(value);
        case 'ExpoChallenge':
          return ExpoChallenge.fromJson(value);
        case 'ExpoChallengeQuestionsInner':
          return ExpoChallengeQuestionsInner.fromJson(value);
        case 'ExpoChallengeQuestionsInnerOptionsInner':
          return ExpoChallengeQuestionsInnerOptionsInner.fromJson(value);
        case 'ExpoChallengeResult':
          return ExpoChallengeResult.fromJson(value);
        case 'ExpoChallengeResultResultsInner':
          return ExpoChallengeResultResultsInner.fromJson(value);
        case 'ExpoChecklist':
          return ExpoChecklist.fromJson(value);
        case 'ExpoChecklistChallenge':
          return ExpoChecklistChallenge.fromJson(value);
        case 'ExpoChecklistPost':
          return ExpoChecklistPost.fromJson(value);
        case 'ExpoChecklistStep':
          return ExpoChecklistStep.fromJson(value);
        case 'ExpoQuestion':
          return ExpoQuestion.fromJson(value);
        case 'ExpoQuestionInput':
          return ExpoQuestionInput.fromJson(value);
        case 'ExpoQuestionList':
          return ExpoQuestionList.fromJson(value);
        case 'ExpoQuestionOption':
          return ExpoQuestionOption.fromJson(value);
        case 'ExpoSetCount':
          return ExpoSetCount.fromJson(value);
        case 'FeatureLimit':
          return FeatureLimit.fromJson(value);
        case 'FeedPage':
          return FeedPage.fromJson(value);
        case 'FeedPost':
          return FeedPost.fromJson(value);
        case 'FeedPostRepostOf':
          return FeedPostRepostOf.fromJson(value);
        case 'FinanceAttention':
          return FinanceAttention.fromJson(value);
        case 'FinanceAttentionItemsInner':
          return FinanceAttentionItemsInner.fromJson(value);
        case 'FinanceDetail':
          return FinanceDetail.fromJson(value);
        case 'FinanceDetailEntitlement':
          return FinanceDetailEntitlement.fromJson(value);
        case 'FinanceDetailInvoice':
          return FinanceDetailInvoice.fromJson(value);
        case 'FinanceDetailSubscription':
          return FinanceDetailSubscription.fromJson(value);
        case 'FinanceExport':
          return FinanceExport.fromJson(value);
        case 'FinancePayment':
          return FinancePayment.fromJson(value);
        case 'FinancePaymentPage':
          return FinancePaymentPage.fromJson(value);
        case 'FinanceReconciliation':
          return FinanceReconciliation.fromJson(value);
        case 'FinanceReconciliationIssuesInner':
          return FinanceReconciliationIssuesInner.fromJson(value);
        case 'FinanceRefund':
          return FinanceRefund.fromJson(value);
        case 'FinanceSummary':
          return FinanceSummary.fromJson(value);
        case 'FinanceSummaryLinesInner':
          return FinanceSummaryLinesInner.fromJson(value);
        case 'FinishFocusBody':
          return FinishFocusBody.fromJson(value);
        case 'FlagSet':
          return FlagSet.fromJson(value);
        case 'FlagsView':
          return FlagsView.fromJson(value);
        case 'FlagsViewFlagsInner':
          return FlagsViewFlagsInner.fromJson(value);
        case 'FlagsViewSwitchesInner':
          return FlagsViewSwitchesInner.fromJson(value);
        case 'FlameDashBoardOptIn':
          return FlameDashBoardOptIn.fromJson(value);
        case 'FlameDashBoardOptInBody':
          return FlameDashBoardOptInBody.fromJson(value);
        case 'FlameDashBoardRow':
          return FlameDashBoardRow.fromJson(value);
        case 'FlameDashCourse':
          return FlameDashCourse.fromJson(value);
        case 'FlameDashGate':
          return FlameDashGate.fromJson(value);
        case 'FlameDashLane':
          return FlameDashLane.fromJson(value);
        case 'FlameDashResult':
          return FlameDashResult.fromJson(value);
        case 'FlameDashReview':
          return FlameDashReview.fromJson(value);
        case 'FlameDashRules':
          return FlameDashRules.fromJson(value);
        case 'FlameDashRulesLanesPerGate':
          return FlameDashRulesLanesPerGate.fromJson(value);
        case 'FlameDashStartBody':
          return FlameDashStartBody.fromJson(value);
        case 'FlameDashState':
          return FlameDashState.fromJson(value);
        case 'FlameDashSubmitBody':
          return FlameDashSubmitBody.fromJson(value);
        case 'FlameDashSubmitBodyChoicesInner':
          return FlameDashSubmitBodyChoicesInner.fromJson(value);
        case 'FocusGoal':
          return FocusGoal.fromJson(value);
        case 'FocusGoalBody':
          return FocusGoalBody.fromJson(value);
        case 'FocusSession':
          return FocusSession.fromJson(value);
        case 'FocusStats':
          return FocusStats.fromJson(value);
        case 'FocusStatsDaysInner':
          return FocusStatsDaysInner.fromJson(value);
        case 'FocusStatsExamsInner':
          return FocusStatsExamsInner.fromJson(value);
        case 'FocusStatsSubjectsInner':
          return FocusStatsSubjectsInner.fromJson(value);
        case 'FollowRequestAnswer':
          return FollowRequestAnswer.fromJson(value);
        case 'FollowRequestAnswerBody':
          return FollowRequestAnswerBody.fromJson(value);
        case 'FollowRequestCount':
          return FollowRequestCount.fromJson(value);
        case 'FollowState':
          return FollowStateTypeTransformer().decode(value);
        case 'ForwardBody':
          return ForwardBody.fromJson(value);
        case 'ForwardResult':
          return ForwardResult.fromJson(value);
        case 'GameRules':
          return GameRules.fromJson(value);
        case 'GameRulesDailySpin':
          return GameRulesDailySpin.fromJson(value);
        case 'GameRulesSleep':
          return GameRulesSleep.fromJson(value);
        case 'GlossaryList':
          return GlossaryList.fromJson(value);
        case 'GlossaryListItemsInner':
          return GlossaryListItemsInner.fromJson(value);
        case 'GoogleSignInBody':
          return GoogleSignInBody.fromJson(value);
        case 'GradedAnswer':
          return GradedAnswer.fromJson(value);
        case 'GrantStaffRoleBody':
          return GrantStaffRoleBody.fromJson(value);
        case 'GrowthCard':
          return GrowthCard.fromJson(value);
        case 'GuardianApproveBody':
          return GuardianApproveBody.fromJson(value);
        case 'GuardianApproved':
          return GuardianApproved.fromJson(value);
        case 'GuardianChild':
          return GuardianChild.fromJson(value);
        case 'GuardianChildList':
          return GuardianChildList.fromJson(value);
        case 'GuardianChildSummary':
          return GuardianChildSummary.fromJson(value);
        case 'GuardianChildSummaryStudyMinutesLast7DaysInner':
          return GuardianChildSummaryStudyMinutesLast7DaysInner.fromJson(value);
        case 'GuardianDeclineBody':
          return GuardianDeclineBody.fromJson(value);
        case 'GuardianDeleteChildBody':
          return GuardianDeleteChildBody.fromJson(value);
        case 'GuardianDeleteChildResult':
          return GuardianDeleteChildResult.fromJson(value);
        case 'GuardianNotice':
          return GuardianNotice.fromJson(value);
        case 'GuardianNoticeSectionsInner':
          return GuardianNoticeSectionsInner.fromJson(value);
        case 'GuardianPairing':
          return GuardianPairing.fromJson(value);
        case 'GuardianRequestCreated':
          return GuardianRequestCreated.fromJson(value);
        case 'GuardianRequestStatus':
          return GuardianRequestStatus.fromJson(value);
        case 'GuestSessionBody':
          return GuestSessionBody.fromJson(value);
        case 'HealthResponse':
          return HealthResponse.fromJson(value);
        case 'InstituteBatch':
          return InstituteBatch.fromJson(value);
        case 'InstituteCodeBody':
          return InstituteCodeBody.fromJson(value);
        case 'InstituteNotice':
          return InstituteNotice.fromJson(value);
        case 'InstitutePreview':
          return InstitutePreview.fromJson(value);
        case 'InstituteSharedItem':
          return InstituteSharedItem.fromJson(value);
        case 'InstitutionAdminRow':
          return InstitutionAdminRow.fromJson(value);
        case 'InstitutionDetail':
          return InstitutionDetail.fromJson(value);
        case 'InstitutionDetailInstitution':
          return InstitutionDetailInstitution.fromJson(value);
        case 'InstitutionInvite':
          return InstitutionInvite.fromJson(value);
        case 'InstitutionInviteBody':
          return InstitutionInviteBody.fromJson(value);
        case 'InstitutionInviteRevoked':
          return InstitutionInviteRevoked.fromJson(value);
        case 'InstitutionInviteRole':
          return InstitutionInviteRoleTypeTransformer().decode(value);
        case 'InstitutionInviteSent':
          return InstitutionInviteSent.fromJson(value);
        case 'InstitutionInviteStatus':
          return InstitutionInviteStatusTypeTransformer().decode(value);
        case 'InstitutionList':
          return InstitutionList.fromJson(value);
        case 'InstitutionOk':
          return InstitutionOk.fromJson(value);
        case 'InstitutionOnboarding':
          return InstitutionOnboarding.fromJson(value);
        case 'InstitutionOnboardingStatus':
          return InstitutionOnboardingStatusTypeTransformer().decode(value);
        case 'InstitutionStatus':
          return InstitutionStatusTypeTransformer().decode(value);
        case 'InstitutionSummary':
          return InstitutionSummary.fromJson(value);
        case 'InstitutionType':
          return InstitutionTypeTypeTransformer().decode(value);
        case 'InviteAccepted':
          return InviteAccepted.fromJson(value);
        case 'InvitePreview':
          return InvitePreview.fromJson(value);
        case 'InvitePreviewBody':
          return InvitePreviewBody.fromJson(value);
        case 'InviteStatus':
          return InviteStatusTypeTransformer().decode(value);
        case 'InvoiceLink':
          return InvoiceLink.fromJson(value);
        case 'InvoiceList':
          return InvoiceList.fromJson(value);
        case 'InvoiceView':
          return InvoiceView.fromJson(value);
        case 'InvoiceViewRefundReceipt':
          return InvoiceViewRefundReceipt.fromJson(value);
        case 'JobResult':
          return JobResult.fromJson(value);
        case 'JoinInstituteBody':
          return JoinInstituteBody.fromJson(value);
        case 'JoinRequestDecision':
          return JoinRequestDecision.fromJson(value);
        case 'JoinRequestList':
          return JoinRequestList.fromJson(value);
        case 'JoinRequestResult':
          return JoinRequestResult.fromJson(value);
        case 'JoinRequestView':
          return JoinRequestView.fromJson(value);
        case 'JoinRoomBody':
          return JoinRoomBody.fromJson(value);
        case 'JoinSquadBody':
          return JoinSquadBody.fromJson(value);
        case 'KnownPapers':
          return KnownPapers.fromJson(value);
        case 'LampRing':
          return LampRing.fromJson(value);
        case 'LeaderboardEntry':
          return LeaderboardEntry.fromJson(value);
        case 'LeaderboardOptIn':
          return LeaderboardOptIn.fromJson(value);
        case 'LeaderboardOptInBody':
          return LeaderboardOptInBody.fromJson(value);
        case 'LearningPath':
          return LearningPath.fromJson(value);
        case 'LearningPathItem':
          return LearningPathItem.fromJson(value);
        case 'LearningPathItemBlockedBy':
          return LearningPathItemBlockedBy.fromJson(value);
        case 'LeaveInstituteResult':
          return LeaveInstituteResult.fromJson(value);
        case 'LeaveSquadResult':
          return LeaveSquadResult.fromJson(value);
        case 'Lesson':
          return Lesson.fromJson(value);
        case 'LessonCompleteBody':
          return LessonCompleteBody.fromJson(value);
        case 'LessonDraft':
          return LessonDraft.fromJson(value);
        case 'LessonForReview':
          return LessonForReview.fromJson(value);
        case 'LessonSource':
          return LessonSource.fromJson(value);
        case 'MarkingScheme':
          return MarkingScheme.fromJson(value);
        case 'MarkingSection':
          return MarkingSection.fromJson(value);
        case 'Marks':
          return Marks.fromJson(value);
        case 'MasterySummary':
          return MasterySummary.fromJson(value);
        case 'MasterySummaryByExamInner':
          return MasterySummaryByExamInner.fromJson(value);
        case 'Me':
          return Me.fromJson(value);
        case 'MeBadges':
          return MeBadges.fromJson(value);
        case 'MediaSignBody':
          return MediaSignBody.fromJson(value);
        case 'MediaSignature':
          return MediaSignature.fromJson(value);
        case 'MessageInfo':
          return MessageInfo.fromJson(value);
        case 'MessageInfoSeenInner':
          return MessageInfoSeenInner.fromJson(value);
        case 'MilestoneCheck':
          return MilestoneCheck.fromJson(value);
        case 'MilestoneItem':
          return MilestoneItem.fromJson(value);
        case 'MilestoneList':
          return MilestoneList.fromJson(value);
        case 'Mistake':
          return Mistake.fromJson(value);
        case 'MistakePage':
          return MistakePage.fromJson(value);
        case 'MockAllowance':
          return MockAllowance.fromJson(value);
        case 'MockAnalysis':
          return MockAnalysis.fromJson(value);
        case 'MockAnswersSaved':
          return MockAnswersSaved.fromJson(value);
        case 'MockAttemptListItem':
          return MockAttemptListItem.fromJson(value);
        case 'MockAttemptPage':
          return MockAttemptPage.fromJson(value);
        case 'MockAttemptState':
          return MockAttemptState.fromJson(value);
        case 'MockBrief':
          return MockBrief.fromJson(value);
        case 'MockBriefSectionsInner':
          return MockBriefSectionsInner.fromJson(value);
        case 'MockCoverage':
          return MockCoverage.fromJson(value);
        case 'MockCoverageRow':
          return MockCoverageRow.fromJson(value);
        case 'MockCoverageRowDifficulty':
          return MockCoverageRowDifficulty.fromJson(value);
        case 'MockCoverageRowSectionsInner':
          return MockCoverageRowSectionsInner.fromJson(value);
        case 'MockCoverageTargets':
          return MockCoverageTargets.fromJson(value);
        case 'MockCoverageTargetsMix':
          return MockCoverageTargetsMix.fromJson(value);
        case 'MockKind':
          return MockKindTypeTransformer().decode(value);
        case 'MockList':
          return MockList.fromJson(value);
        case 'MockMode':
          return MockModeTypeTransformer().decode(value);
        case 'MockReport':
          return MockReport.fromJson(value);
        case 'MockSectionView':
          return MockSectionView.fromJson(value);
        case 'MockSummary':
          return MockSummary.fromJson(value);
        case 'ModAction':
          return ModActionTypeTransformer().decode(value);
        case 'ModAppeal':
          return ModAppeal.fromJson(value);
        case 'ModAppealDecideBody':
          return ModAppealDecideBody.fromJson(value);
        case 'ModAppealDecided':
          return ModAppealDecided.fromJson(value);
        case 'ModAppealPage':
          return ModAppealPage.fromJson(value);
        case 'ModCase':
          return ModCase.fromJson(value);
        case 'ModCaseDetail':
          return ModCaseDetail.fromJson(value);
        case 'ModCaseDetailReportsInner':
          return ModCaseDetailReportsInner.fromJson(value);
        case 'ModCasePage':
          return ModCasePage.fromJson(value);
        case 'ModDecideBody':
          return ModDecideBody.fromJson(value);
        case 'ModDecided':
          return ModDecided.fromJson(value);
        case 'ModDecidedSanction':
          return ModDecidedSanction.fromJson(value);
        case 'ModLiftBody':
          return ModLiftBody.fromJson(value);
        case 'ModLifted':
          return ModLifted.fromJson(value);
        case 'ModLookup':
          return ModLookup.fromJson(value);
        case 'ModLookupBody':
          return ModLookupBody.fromJson(value);
        case 'ModSanction':
          return ModSanction.fromJson(value);
        case 'ModSummary':
          return ModSummary.fromJson(value);
        case 'ModUserRecord':
          return ModUserRecord.fromJson(value);
        case 'ModUserRecordUser':
          return ModUserRecordUser.fromJson(value);
        case 'MuteSquadBody':
          return MuteSquadBody.fromJson(value);
        case 'MyDataExport':
          return MyDataExport.fromJson(value);
        case 'MyGuardian':
          return MyGuardian.fromJson(value);
        case 'MyInstitute':
          return MyInstitute.fromJson(value);
        case 'MyInstituteResponse':
          return MyInstituteResponse.fromJson(value);
        case 'MyLimits':
          return MyLimits.fromJson(value);
        case 'MyLimitsProOnlyInner':
          return MyLimitsProOnlyInner.fromJson(value);
        case 'MyProgress':
          return MyProgress.fromJson(value);
        case 'MyReferral':
          return MyReferral.fromJson(value);
        case 'MyReferralInvitedBy':
          return MyReferralInvitedBy.fromJson(value);
        case 'MyReferralInvitesInner':
          return MyReferralInvitesInner.fromJson(value);
        case 'MySanctions':
          return MySanctions.fromJson(value);
        case 'MySanctionsItemsInner':
          return MySanctionsItemsInner.fromJson(value);
        case 'MyStickerCode':
          return MyStickerCode.fromJson(value);
        case 'MySubscription':
          return MySubscription.fromJson(value);
        case 'MyTicketThread':
          return MyTicketThread.fromJson(value);
        case 'MyTickets':
          return MyTickets.fromJson(value);
        case 'NextAction':
          return NextAction.fromJson(value);
        case 'NextActionKind':
          return NextActionKindTypeTransformer().decode(value);
        case 'NextActions':
          return NextActions.fromJson(value);
        case 'Notice':
          return Notice.fromJson(value);
        case 'NoticeOpened':
          return NoticeOpened.fromJson(value);
        case 'NoticePage':
          return NoticePage.fromJson(value);
        case 'NoticesRead':
          return NoticesRead.fromJson(value);
        case 'NudgeBody':
          return NudgeBody.fromJson(value);
        case 'NudgeList':
          return NudgeList.fromJson(value);
        case 'NudgeListItemsInner':
          return NudgeListItemsInner.fromJson(value);
        case 'Ok':
          return Ok.fromJson(value);
        case 'OkResponse':
          return OkResponse.fromJson(value);
        case 'OnboardInstitutionBody':
          return OnboardInstitutionBody.fromJson(value);
        case 'OnboardInstitutionBodyMentorsInner':
          return OnboardInstitutionBodyMentorsInner.fromJson(value);
        case 'OnboardInstitutionBodySeatPlan':
          return OnboardInstitutionBodySeatPlan.fromJson(value);
        case 'OnboardInstitutionResult':
          return OnboardInstitutionResult.fromJson(value);
        case 'OpenDirectChatBody':
          return OpenDirectChatBody.fromJson(value);
        case 'OpenTicketBody':
          return OpenTicketBody.fromJson(value);
        case 'OpsSummary':
          return OpsSummary.fromJson(value);
        case 'OpsSummarySourcesInner':
          return OpsSummarySourcesInner.fromJson(value);
        case 'OtpPurpose':
          return OtpPurposeTypeTransformer().decode(value);
        case 'OtpRequestBody':
          return OtpRequestBody.fromJson(value);
        case 'OtpRequestResponse':
          return OtpRequestResponse.fromJson(value);
        case 'OtpVerifyBody':
          return OtpVerifyBody.fromJson(value);
        case 'OtpVerifyResponse':
          return OtpVerifyResponse.fromJson(value);
        case 'PaperAutoPublishBody':
          return PaperAutoPublishBody.fromJson(value);
        case 'PaperAutoPublishResult':
          return PaperAutoPublishResult.fromJson(value);
        case 'PaperIngestBody':
          return PaperIngestBody.fromJson(value);
        case 'PaperIngestItem':
          return PaperIngestItem.fromJson(value);
        case 'PaperIngestResult':
          return PaperIngestResult.fromJson(value);
        case 'PaperList':
          return PaperList.fromJson(value);
        case 'PaperNoticeIngestBody':
          return PaperNoticeIngestBody.fromJson(value);
        case 'PaperNoticeIngestResult':
          return PaperNoticeIngestResult.fromJson(value);
        case 'PaperNoticeItem':
          return PaperNoticeItem.fromJson(value);
        case 'PaperQuestion':
          return PaperQuestion.fromJson(value);
        case 'PaperQuestionIngestBody':
          return PaperQuestionIngestBody.fromJson(value);
        case 'PaperQuestionIngestItem':
          return PaperQuestionIngestItem.fromJson(value);
        case 'PaperQuestionIngestItemOptionsInner':
          return PaperQuestionIngestItemOptionsInner.fromJson(value);
        case 'PaperQuestionIngestResult':
          return PaperQuestionIngestResult.fromJson(value);
        case 'PaperQuestionKind':
          return PaperQuestionKindTypeTransformer().decode(value);
        case 'PaperQuestionList':
          return PaperQuestionList.fromJson(value);
        case 'PaperQuestionPart':
          return PaperQuestionPart.fromJson(value);
        case 'PaperQuestionStatus':
          return PaperQuestionStatusTypeTransformer().decode(value);
        case 'PaperReviewState':
          return PaperReviewStateTypeTransformer().decode(value);
        case 'PaperSet':
          return PaperSet.fromJson(value);
        case 'PaperSetPaper':
          return PaperSetPaper.fromJson(value);
        case 'PaperStatusBody':
          return PaperStatusBody.fromJson(value);
        case 'PaperStatusResult':
          return PaperStatusResult.fromJson(value);
        case 'PaperType':
          return PaperTypeTypeTransformer().decode(value);
        case 'PapersRekeyResult':
          return PapersRekeyResult.fromJson(value);
        case 'PapersRunResult':
          return PapersRunResult.fromJson(value);
        case 'PapersServiceStatus':
          return PapersServiceStatus.fromJson(value);
        case 'PasskeyList':
          return PasskeyList.fromJson(value);
        case 'PasskeyListItemsInner':
          return PasskeyListItemsInner.fromJson(value);
        case 'PasskeyLoginBody':
          return PasskeyLoginBody.fromJson(value);
        case 'PasskeyOptions':
          return PasskeyOptions.fromJson(value);
        case 'PasskeyRegisterBody':
          return PasskeyRegisterBody.fromJson(value);
        case 'PasskeyRegistered':
          return PasskeyRegistered.fromJson(value);
        case 'PasswordLoginBody':
          return PasswordLoginBody.fromJson(value);
        case 'PasswordResetBody':
          return PasswordResetBody.fromJson(value);
        case 'PastPaper':
          return PastPaper.fromJson(value);
        case 'PermissionDef':
          return PermissionDef.fromJson(value);
        case 'PersonPage':
          return PersonPage.fromJson(value);
        case 'PersonRow':
          return PersonRow.fromJson(value);
        case 'PinMessageBody':
          return PinMessageBody.fromJson(value);
        case 'Plan':
          return Plan.fromJson(value);
        case 'PlanDays':
          return PlanDays.fromJson(value);
        case 'PlanDaysDaysInner':
          return PlanDaysDaysInner.fromJson(value);
        case 'PlanExam':
          return PlanExam.fromJson(value);
        case 'PlanItem':
          return PlanItem.fromJson(value);
        case 'PlanItemKind':
          return PlanItemKindTypeTransformer().decode(value);
        case 'PlanItemStatus':
          return PlanItemStatusTypeTransformer().decode(value);
        case 'PlayVerifyResult':
          return PlayVerifyResult.fromJson(value);
        case 'PostAuthor':
          return PostAuthor.fromJson(value);
        case 'PostChatBody':
          return PostChatBody.fromJson(value);
        case 'PostComment':
          return PostComment.fromJson(value);
        case 'PostCommentReplyTo':
          return PostCommentReplyTo.fromJson(value);
        case 'PostImage':
          return PostImage.fromJson(value);
        case 'PostUploadBody':
          return PostUploadBody.fromJson(value);
        case 'PostUploadTicket':
          return PostUploadTicket.fromJson(value);
        case 'PostViewsBody':
          return PostViewsBody.fromJson(value);
        case 'PostViewsRecorded':
          return PostViewsRecorded.fromJson(value);
        case 'PracticeAnswerBody':
          return PracticeAnswerBody.fromJson(value);
        case 'PracticeAnswerResult':
          return PracticeAnswerResult.fromJson(value);
        case 'PracticeMode':
          return PracticeModeTypeTransformer().decode(value);
        case 'PracticeSession':
          return PracticeSession.fromJson(value);
        case 'PracticeTrend':
          return PracticeTrend.fromJson(value);
        case 'PracticeTrendWeeksInner':
          return PracticeTrendWeeksInner.fromJson(value);
        case 'PracticeUsage':
          return PracticeUsage.fromJson(value);
        case 'Product':
          return Product.fromJson(value);
        case 'ProductList':
          return ProductList.fromJson(value);
        case 'ProductPromo':
          return ProductPromo.fromJson(value);
        case 'ProfileAnswers':
          return ProfileAnswers.fromJson(value);
        case 'PublicProfile':
          return PublicProfile.fromJson(value);
        case 'PurchaseView':
          return PurchaseView.fromJson(value);
        case 'PurchaseViewRefund':
          return PurchaseViewRefund.fromJson(value);
        case 'PushTokenAck':
          return PushTokenAck.fromJson(value);
        case 'PutAlertSettingsBody':
          return PutAlertSettingsBody.fromJson(value);
        case 'PutAnalyticsConsentBody':
          return PutAnalyticsConsentBody.fromJson(value);
        case 'PutPlanBody':
          return PutPlanBody.fromJson(value);
        case 'PutSocialSettingsBody':
          return PutSocialSettingsBody.fromJson(value);
        case 'PyqFacets':
          return PyqFacets.fromJson(value);
        case 'PyqFacetsSubjectsInner':
          return PyqFacetsSubjectsInner.fromJson(value);
        case 'PyqFacetsYearsInner':
          return PyqFacetsYearsInner.fromJson(value);
        case 'PyqItem':
          return PyqItem.fromJson(value);
        case 'PyqPage':
          return PyqPage.fromJson(value);
        case 'Qualification':
          return QualificationTypeTransformer().decode(value);
        case 'Question':
          return Question.fromJson(value);
        case 'QuestionDraft':
          return QuestionDraft.fromJson(value);
        case 'QuestionDraftOptionsInner':
          return QuestionDraftOptionsInner.fromJson(value);
        case 'QuestionDraftPyq':
          return QuestionDraftPyq.fromJson(value);
        case 'QuestionDraftSource':
          return QuestionDraftSource.fromJson(value);
        case 'QuestionForReview':
          return QuestionForReview.fromJson(value);
        case 'QuestionForReviewOptionsInner':
          return QuestionForReviewOptionsInner.fromJson(value);
        case 'QuestionForReviewPyq':
          return QuestionForReviewPyq.fromJson(value);
        case 'QuestionForReviewSource':
          return QuestionForReviewSource.fromJson(value);
        case 'QuestionKind':
          return QuestionKindTypeTransformer().decode(value);
        case 'QuestionOption':
          return QuestionOption.fromJson(value);
        case 'QuestionReportAck':
          return QuestionReportAck.fromJson(value);
        case 'QuestionReportBody':
          return QuestionReportBody.fromJson(value);
        case 'QuestionSource':
          return QuestionSource.fromJson(value);
        case 'QuestionSourcePyq':
          return QuestionSourcePyq.fromJson(value);
        case 'QuestionTime':
          return QuestionTime.fromJson(value);
        case 'Rank':
          return Rank.fromJson(value);
        case 'RankChange':
          return RankChange.fromJson(value);
        case 'RankingEntry':
          return RankingEntry.fromJson(value);
        case 'Rankings':
          return Rankings.fromJson(value);
        case 'RankingsMe':
          return RankingsMe.fromJson(value);
        case 'RankingsSquadsInner':
          return RankingsSquadsInner.fromJson(value);
        case 'RazorpayWebhookAck':
          return RazorpayWebhookAck.fromJson(value);
        case 'ReactBody':
          return ReactBody.fromJson(value);
        case 'ReactionCounts':
          return ReactionCounts.fromJson(value);
        case 'ReactionType':
          return ReactionTypeTypeTransformer().decode(value);
        case 'ReadinessBar':
          return ReadinessBar.fromJson(value);
        case 'ReadinessLabel':
          return ReadinessLabelTypeTransformer().decode(value);
        case 'ReadinessMeter':
          return ReadinessMeter.fromJson(value);
        case 'ReadinessMeterCoverage':
          return ReadinessMeterCoverage.fromJson(value);
        case 'ReadinessTrend':
          return ReadinessTrend.fromJson(value);
        case 'ReadinessTrendPointsInner':
          return ReadinessTrendPointsInner.fromJson(value);
        case 'RedeemStickerCodeBody':
          return RedeemStickerCodeBody.fromJson(value);
        case 'RefreshBody':
          return RefreshBody.fromJson(value);
        case 'RefundBody':
          return RefundBody.fromJson(value);
        case 'RefundReason':
          return RefundReasonTypeTransformer().decode(value);
        case 'RefundResult':
          return RefundResult.fromJson(value);
        case 'RegisterPushTokenBody':
          return RegisterPushTokenBody.fromJson(value);
        case 'RejectExamChangeBody':
          return RejectExamChangeBody.fromJson(value);
        case 'RelightItem':
          return RelightItem.fromJson(value);
        case 'RelightQueue':
          return RelightQueue.fromJson(value);
        case 'RemoveDistractingAppBody':
          return RemoveDistractingAppBody.fromJson(value);
        case 'RemovePeerBody':
          return RemovePeerBody.fromJson(value);
        case 'ReplyDeleted':
          return ReplyDeleted.fromJson(value);
        case 'ReportChatBody':
          return ReportChatBody.fromJson(value);
        case 'ReportPostBody':
          return ReportPostBody.fromJson(value);
        case 'ReportRoomBody':
          return ReportRoomBody.fromJson(value);
        case 'ReportStatus':
          return ReportStatusTypeTransformer().decode(value);
        case 'ReportStatusBody':
          return ReportStatusBody.fromJson(value);
        case 'ReportStatusResult':
          return ReportStatusResult.fromJson(value);
        case 'ReportedResult':
          return ReportedResult.fromJson(value);
        case 'ResetStaffTotpBody':
          return ResetStaffTotpBody.fromJson(value);
        case 'RevealedEmail':
          return RevealedEmail.fromJson(value);
        case 'ReviewDecision':
          return ReviewDecisionTypeTransformer().decode(value);
        case 'ReviewDecisionBody':
          return ReviewDecisionBody.fromJson(value);
        case 'ReviewDecisionResult':
          return ReviewDecisionResult.fromJson(value);
        case 'ReviewKind':
          return ReviewKindTypeTransformer().decode(value);
        case 'ReviewQueueItem':
          return ReviewQueueItem.fromJson(value);
        case 'ReviewQueuePage':
          return ReviewQueuePage.fromJson(value);
        case 'ReviewReport':
          return ReviewReport.fromJson(value);
        case 'ReviewReportPage':
          return ReviewReportPage.fromJson(value);
        case 'ReviewSummary':
          return ReviewSummary.fromJson(value);
        case 'RevokeStaffRoleBody':
          return RevokeStaffRoleBody.fromJson(value);
        case 'RingCounts':
          return RingCounts.fromJson(value);
        case 'Role':
          return RoleTypeTransformer().decode(value);
        case 'RoleMatrix':
          return RoleMatrix.fromJson(value);
        case 'RoleMatrixRolesInner':
          return RoleMatrixRolesInner.fromJson(value);
        case 'RolePermissionsSet':
          return RolePermissionsSet.fromJson(value);
        case 'Room':
          return Room.fromJson(value);
        case 'RoomDone':
          return RoomDone.fromJson(value);
        case 'RoomIceServer':
          return RoomIceServer.fromJson(value);
        case 'RoomList':
          return RoomList.fromJson(value);
        case 'RoomListItem':
          return RoomListItem.fromJson(value);
        case 'RoomPeer':
          return RoomPeer.fromJson(value);
        case 'RoomSignal':
          return RoomSignal.fromJson(value);
        case 'RoomSignalKind':
          return RoomSignalKindTypeTransformer().decode(value);
        case 'RoomSignalList':
          return RoomSignalList.fromJson(value);
        case 'RoomState':
          return RoomState.fromJson(value);
        case 'RotateInviteBody':
          return RotateInviteBody.fromJson(value);
        case 'SaveCosmeticBody':
          return SaveCosmeticBody.fromJson(value);
        case 'SaveDistractingAppBody':
          return SaveDistractingAppBody.fromJson(value);
        case 'SaveLessonBody':
          return SaveLessonBody.fromJson(value);
        case 'SaveMockAnswersBody':
          return SaveMockAnswersBody.fromJson(value);
        case 'SaveMockAnswersBodyAnswersInner':
          return SaveMockAnswersBodyAnswersInner.fromJson(value);
        case 'SaveQuestionBody':
          return SaveQuestionBody.fromJson(value);
        case 'SaveReplyBody':
          return SaveReplyBody.fromJson(value);
        case 'SavedMockAnswer':
          return SavedMockAnswer.fromJson(value);
        case 'SavedReplies':
          return SavedReplies.fromJson(value);
        case 'SavedReply':
          return SavedReply.fromJson(value);
        case 'SearchPerson':
          return SearchPerson.fromJson(value);
        case 'SearchResult':
          return SearchResult.fromJson(value);
        case 'SeasonChallenge':
          return SeasonChallenge.fromJson(value);
        case 'SeasonChallengeList':
          return SeasonChallengeList.fromJson(value);
        case 'SeatPlanCheckout':
          return SeatPlanCheckout.fromJson(value);
        case 'SeatPlanCheckoutBody':
          return SeatPlanCheckoutBody.fromJson(value);
        case 'SeatPlanCheckoutCheckout':
          return SeatPlanCheckoutCheckout.fromJson(value);
        case 'SeatPlanRow':
          return SeatPlanRow.fromJson(value);
        case 'SeatPlanStatus':
          return SeatPlanStatusTypeTransformer().decode(value);
        case 'SectionResult':
          return SectionResult.fromJson(value);
        case 'SelfRefundResult':
          return SelfRefundResult.fromJson(value);
        case 'SendDirectMessageBody':
          return SendDirectMessageBody.fromJson(value);
        case 'SendSignalBody':
          return SendSignalBody.fromJson(value);
        case 'SentAlert':
          return SentAlert.fromJson(value);
        case 'SentAlerts':
          return SentAlerts.fromJson(value);
        case 'SessionGranted':
          return SessionGranted.fromJson(value);
        case 'SetFlagBody':
          return SetFlagBody.fromJson(value);
        case 'SetPasswordBody':
          return SetPasswordBody.fromJson(value);
        case 'SetPromoBody':
          return SetPromoBody.fromJson(value);
        case 'SetRolePermissionsBody':
          return SetRolePermissionsBody.fromJson(value);
        case 'SetSettingBody':
          return SetSettingBody.fromJson(value);
        case 'SetSquadAdminBody':
          return SetSquadAdminBody.fromJson(value);
        case 'SetStaffEnabledBody':
          return SetStaffEnabledBody.fromJson(value);
        case 'SetSwitchBody':
          return SetSwitchBody.fromJson(value);
        case 'SettingSet':
          return SettingSet.fromJson(value);
        case 'SettingView':
          return SettingView.fromJson(value);
        case 'SettingsList':
          return SettingsList.fromJson(value);
        case 'ShareExpoResultBody':
          return ShareExpoResultBody.fromJson(value);
        case 'SharePostBody':
          return SharePostBody.fromJson(value);
        case 'ShareToChatBody':
          return ShareToChatBody.fromJson(value);
        case 'ShareToChatResult':
          return ShareToChatResult.fromJson(value);
        case 'ShowStudyingBody':
          return ShowStudyingBody.fromJson(value);
        case 'SignInMethods':
          return SignInMethods.fromJson(value);
        case 'SignalSent':
          return SignalSent.fromJson(value);
        case 'SiteChangeAck':
          return SiteChangeAck.fromJson(value);
        case 'SiteChangeWebhookBody':
          return SiteChangeWebhookBody.fromJson(value);
        case 'SocialSettings':
          return SocialSettings.fromJson(value);
        case 'SparksLedger':
          return SparksLedger.fromJson(value);
        case 'SparksLedgerEntry':
          return SparksLedgerEntry.fromJson(value);
        case 'SparksOverview':
          return SparksOverview.fromJson(value);
        case 'SparksOverviewLast30Days':
          return SparksOverviewLast30Days.fromJson(value);
        case 'SparksOverviewTopItemsInner':
          return SparksOverviewTopItemsInner.fromJson(value);
        case 'SpecialCategory':
          return SpecialCategoryTypeTransformer().decode(value);
        case 'SpinPrize':
          return SpinPrize.fromJson(value);
        case 'Squad':
          return Squad.fromJson(value);
        case 'SquadDetail':
          return SquadDetail.fromJson(value);
        case 'SquadList':
          return SquadList.fromJson(value);
        case 'SquadMemberView':
          return SquadMemberView.fromJson(value);
        case 'SquadRanking':
          return SquadRanking.fromJson(value);
        case 'SquadRankingItemsInner':
          return SquadRankingItemsInner.fromJson(value);
        case 'SquadSearchHit':
          return SquadSearchHit.fromJson(value);
        case 'SquadSearchHitSquad':
          return SquadSearchHitSquad.fromJson(value);
        case 'SquadSearchResult':
          return SquadSearchResult.fromJson(value);
        case 'StaffEnabledSet':
          return StaffEnabledSet.fromJson(value);
        case 'StaffList':
          return StaffList.fromJson(value);
        case 'StaffLookup':
          return StaffLookup.fromJson(value);
        case 'StaffLookupBody':
          return StaffLookupBody.fromJson(value);
        case 'StaffMember':
          return StaffMember.fromJson(value);
        case 'StaffMemberRolesInner':
          return StaffMemberRolesInner.fromJson(value);
        case 'StaffRole':
          return StaffRoleTypeTransformer().decode(value);
        case 'StaffRoleChanged':
          return StaffRoleChanged.fromJson(value);
        case 'StaffTotpReset':
          return StaffTotpReset.fromJson(value);
        case 'StallStats':
          return StallStats.fromJson(value);
        case 'StallStatsLeaderboardInner':
          return StallStatsLeaderboardInner.fromJson(value);
        case 'StallStatsRecentRedemptionsInner':
          return StallStatsRecentRedemptionsInner.fromJson(value);
        case 'StarBody':
          return StarBody.fromJson(value);
        case 'StarredList':
          return StarredList.fromJson(value);
        case 'StarredListItemsInner':
          return StarredListItemsInner.fromJson(value);
        case 'StartCheckBody':
          return StartCheckBody.fromJson(value);
        case 'StartFocusBody':
          return StartFocusBody.fromJson(value);
        case 'StartMockBody':
          return StartMockBody.fromJson(value);
        case 'StartPracticeBody':
          return StartPracticeBody.fromJson(value);
        case 'StateMockInfo':
          return StateMockInfo.fromJson(value);
        case 'StateMockInfoMock':
          return StateMockInfoMock.fromJson(value);
        case 'StatewideRank':
          return StatewideRank.fromJson(value);
        case 'StickerCodeLookup':
          return StickerCodeLookup.fromJson(value);
        case 'StickerCodeLookupChallengeScore':
          return StickerCodeLookupChallengeScore.fromJson(value);
        case 'StickerCodeLookupPost':
          return StickerCodeLookupPost.fromJson(value);
        case 'StickerCodeRedeemed':
          return StickerCodeRedeemed.fromJson(value);
        case 'StretchPhase':
          return StretchPhaseTypeTransformer().decode(value);
        case 'StudioCounts':
          return StudioCounts.fromJson(value);
        case 'StudioImportBody':
          return StudioImportBody.fromJson(value);
        case 'StudioImportResult':
          return StudioImportResult.fromJson(value);
        case 'StudioImportResultErrorsInner':
          return StudioImportResultErrorsInner.fromJson(value);
        case 'StudioItem':
          return StudioItem.fromJson(value);
        case 'StudioPage':
          return StudioPage.fromJson(value);
        case 'StudioSaved':
          return StudioSaved.fromJson(value);
        case 'StudioSourceKind':
          return StudioSourceKindTypeTransformer().decode(value);
        case 'StudioSubmitBody':
          return StudioSubmitBody.fromJson(value);
        case 'StudioTopics':
          return StudioTopics.fromJson(value);
        case 'StudioTopicsTopicsInner':
          return StudioTopicsTopicsInner.fromJson(value);
        case 'StudyMap':
          return StudyMap.fromJson(value);
        case 'StudyMapSubjectsInner':
          return StudyMapSubjectsInner.fromJson(value);
        case 'StudyMapTopic':
          return StudyMapTopic.fromJson(value);
        case 'StudyTask':
          return StudyTask.fromJson(value);
        case 'SubmitCheckBody':
          return SubmitCheckBody.fromJson(value);
        case 'SubmitDuelBody':
          return SubmitDuelBody.fromJson(value);
        case 'SubmitDuelBodyAnswersInner':
          return SubmitDuelBodyAnswersInner.fromJson(value);
        case 'SubmitExpoChallengeBody':
          return SubmitExpoChallengeBody.fromJson(value);
        case 'SubmitExpoChallengeBodyAnswersInner':
          return SubmitExpoChallengeBodyAnswersInner.fromJson(value);
        case 'SubscriptionCheckout':
          return SubscriptionCheckout.fromJson(value);
        case 'SubscriptionVerifyResult':
          return SubscriptionVerifyResult.fromJson(value);
        case 'SundayReport':
          return SundayReport.fromJson(value);
        case 'SundayReportPage':
          return SundayReportPage.fromJson(value);
        case 'SundayReportSummary':
          return SundayReportSummary.fromJson(value);
        case 'SupportInbox':
          return SupportInbox.fromJson(value);
        case 'SupportSummary':
          return SupportSummary.fromJson(value);
        case 'SurpriseOdds':
          return SurpriseOdds.fromJson(value);
        case 'SwitchSet':
          return SwitchSet.fromJson(value);
        case 'SyncAction':
          return SyncAction.fromJson(value);
        case 'SyncActionOneOf':
          return SyncActionOneOf.fromJson(value);
        case 'SyncActionOneOf1':
          return SyncActionOneOf1.fromJson(value);
        case 'SyncActionOneOf2':
          return SyncActionOneOf2.fromJson(value);
        case 'SyncActionOneOf3':
          return SyncActionOneOf3.fromJson(value);
        case 'SyncActionResult':
          return SyncActionResult.fromJson(value);
        case 'SyncBatchBody':
          return SyncBatchBody.fromJson(value);
        case 'SyncBatchResult':
          return SyncBatchResult.fromJson(value);
        case 'TaskList':
          return TaskList.fromJson(value);
        case 'TextbookRef':
          return TextbookRef.fromJson(value);
        case 'Ticket':
          return Ticket.fromJson(value);
        case 'TicketCategory':
          return TicketCategoryTypeTransformer().decode(value);
        case 'TicketImage':
          return TicketImage.fromJson(value);
        case 'TicketImageUpload':
          return TicketImageUpload.fromJson(value);
        case 'TicketImageUploadBody':
          return TicketImageUploadBody.fromJson(value);
        case 'TicketMessage':
          return TicketMessage.fromJson(value);
        case 'TicketPriority':
          return TicketPriorityTypeTransformer().decode(value);
        case 'TicketReplyBody':
          return TicketReplyBody.fromJson(value);
        case 'TicketStatus':
          return TicketStatusTypeTransformer().decode(value);
        case 'TicketUpdateBody':
          return TicketUpdateBody.fromJson(value);
        case 'TicketUpdated':
          return TicketUpdated.fromJson(value);
        case 'TodayScreen':
          return TodayScreen.fromJson(value);
        case 'TodayScreenRelight':
          return TodayScreenRelight.fromJson(value);
        case 'ToggleBody':
          return ToggleBody.fromJson(value);
        case 'TokenPair':
          return TokenPair.fromJson(value);
        case 'TopicCheck':
          return TopicCheck.fromJson(value);
        case 'TopicLevel':
          return TopicLevelTypeTransformer().decode(value);
        case 'TopicState':
          return TopicState.fromJson(value);
        case 'TopicStatePage':
          return TopicStatePage.fromJson(value);
        case 'TrophiesSeen':
          return TrophiesSeen.fromJson(value);
        case 'TrophyItem':
          return TrophyItem.fromJson(value);
        case 'TrophyItemProgress':
          return TrophyItemProgress.fromJson(value);
        case 'TrophyList':
          return TrophyList.fromJson(value);
        case 'TrophyTier':
          return TrophyTierTypeTransformer().decode(value);
        case 'UncheckedExam':
          return UncheckedExam.fromJson(value);
        case 'UpdateBatchBody':
          return UpdateBatchBody.fromJson(value);
        case 'UpdateInstitutionBody':
          return UpdateInstitutionBody.fromJson(value);
        case 'UpdateMeBody':
          return UpdateMeBody.fromJson(value);
        case 'UpdatePlanItemBody':
          return UpdatePlanItemBody.fromJson(value);
        case 'UpdateProductBody':
          return UpdateProductBody.fromJson(value);
        case 'UpdateSquadInfoBody':
          return UpdateSquadInfoBody.fromJson(value);
        case 'UpdateTaskBody':
          return UpdateTaskBody.fromJson(value);
        case 'UserExams':
          return UserExams.fromJson(value);
        case 'UserExamsBody':
          return UserExamsBody.fromJson(value);
        case 'UserExamsMain':
          return UserExamsMain.fromJson(value);
        case 'VerifyPaymentBody':
          return VerifyPaymentBody.fromJson(value);
        case 'VerifyPlayPurchaseBody':
          return VerifyPlayPurchaseBody.fromJson(value);
        case 'VerifyResult':
          return VerifyResult.fromJson(value);
        case 'WeeklyLeaderboard':
          return WeeklyLeaderboard.fromJson(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);
