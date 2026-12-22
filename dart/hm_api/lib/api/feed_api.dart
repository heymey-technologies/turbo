//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class FeedApi {
  FeedApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /v1/posts/{postId}/comments' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<Response> addCommentWithHttpInfo(String postId, String idempotencyKey, { CommentBody? commentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/comments'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = commentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<PostComment?> addComment(String postId, String idempotencyKey, { CommentBody? commentBody, }) async {
    final response = await addCommentWithHttpInfo(postId, idempotencyKey,  commentBody: commentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PostComment',) as PostComment;
    
    }
    return null;
  }

  /// Reply to a comment or to a reply (it attaches to the top-level comment). @name mentions notify real accounts once.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<Response> addReplyWithHttpInfo(String commentId, String idempotencyKey, { CommentBody? commentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/comments/{commentId}/replies'
      .replaceAll('{commentId}', commentId);

    // ignore: prefer_final_locals
    Object? postBody = commentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Reply to a comment or to a reply (it attaches to the top-level comment). @name mentions notify real accounts once.
  ///
  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CommentBody] commentBody:
  Future<PostComment?> addReply(String commentId, String idempotencyKey, { CommentBody? commentBody, }) async {
    final response = await addReplyWithHttpInfo(commentId, idempotencyKey,  commentBody: commentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PostComment',) as PostComment;
    
    }
    return null;
  }

  /// Accept (they become my follower) or reject a follow request.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FollowRequestAnswerBody] followRequestAnswerBody:
  Future<Response> answerFollowRequestWithHttpInfo(String userId, String idempotencyKey, { FollowRequestAnswerBody? followRequestAnswerBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/follow-requests/{userId}'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = followRequestAnswerBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Accept (they become my follower) or reject a follow request.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FollowRequestAnswerBody] followRequestAnswerBody:
  Future<FollowRequestAnswer?> answerFollowRequest(String userId, String idempotencyKey, { FollowRequestAnswerBody? followRequestAnswerBody, }) async {
    final response = await answerFollowRequestWithHttpInfo(userId, idempotencyKey,  followRequestAnswerBody: followRequestAnswerBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FollowRequestAnswer',) as FollowRequestAnswer;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/boost/offer' operation and returns the [Response].
  Future<Response> boostOfferWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/boost/offer';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  Future<BoostOffer?> boostOffer() async {
    final response = await boostOfferWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BoostOffer',) as BoostOffer;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/boost' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> boostPostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/boost'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<FeedPost?> boostPost(String postId, String idempotencyKey,) async {
    final response = await boostPostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/posts/{postId}/boost' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<Response> boostStatusWithHttpInfo(String postId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/boost'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<BoostStatus?> boostStatus(String postId,) async {
    final response = await boostStatusWithHttpInfo(postId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BoostStatus',) as BoostStatus;
    
    }
    return null;
  }

  /// Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedBulkBody] deskFeedBulkBody:
  Future<Response> bulkDeskFeedWithHttpInfo(String idempotencyKey, { DeskFeedBulkBody? deskFeedBulkBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed/bulk';

    // ignore: prefer_final_locals
    Object? postBody = deskFeedBulkBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedBulkBody] deskFeedBulkBody:
  Future<DeskFeedBulkResult?> bulkDeskFeed(String idempotencyKey, { DeskFeedBulkBody? deskFeedBulkBody, }) async {
    final response = await bulkDeskFeedWithHttpInfo(idempotencyKey,  deskFeedBulkBody: deskFeedBulkBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedBulkResult',) as DeskFeedBulkResult;
    
    }
    return null;
  }

  /// Write a post, a doubt or a question, with up to 4 images from POST /v1/posts/uploads. No phone numbers, emails or off-app handles.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreatePostBody] createPostBody:
  Future<Response> createPostWithHttpInfo(String idempotencyKey, { CreatePostBody? createPostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts';

    // ignore: prefer_final_locals
    Object? postBody = createPostBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Write a post, a doubt or a question, with up to 4 images from POST /v1/posts/uploads. No phone numbers, emails or off-app handles.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreatePostBody] createPostBody:
  Future<FeedPost?> createPost(String idempotencyKey, { CreatePostBody? createPostBody, }) async {
    final response = await createPostWithHttpInfo(idempotencyKey,  createPostBody: createPostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Ask for a short-lived signed URL to upload one post image (JPEG, PNG or WebP, at most 5 MB). The app strips EXIF and resizes first.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostUploadBody] postUploadBody:
  Future<Response> createPostUploadWithHttpInfo(String idempotencyKey, { PostUploadBody? postUploadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/uploads';

    // ignore: prefer_final_locals
    Object? postBody = postUploadBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Ask for a short-lived signed URL to upload one post image (JPEG, PNG or WebP, at most 5 MB). The app strips EXIF and resizes first.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostUploadBody] postUploadBody:
  Future<PostUploadTicket?> createPostUpload(String idempotencyKey, { PostUploadBody? postUploadBody, }) async {
    final response = await createPostUploadWithHttpInfo(idempotencyKey,  postUploadBody: postUploadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PostUploadTicket',) as PostUploadTicket;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /v1/comments/{commentId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteCommentWithHttpInfo(String commentId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/comments/{commentId}'
      .replaceAll('{commentId}', commentId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Deleted?> deleteComment(String commentId, String idempotencyKey,) async {
    final response = await deleteCommentWithHttpInfo(commentId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Deleted',) as Deleted;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /v1/posts/{postId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deletePostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Deleted?> deletePost(String postId, String idempotencyKey,) async {
    final response = await deletePostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Deleted',) as Deleted;
    
    }
    return null;
  }

  /// Performs an HTTP 'PATCH /v1/posts/{postId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [EditPostBody] editPostBody:
  Future<Response> editPostWithHttpInfo(String postId, String idempotencyKey, { EditPostBody? editPostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = editPostBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [EditPostBody] editPostBody:
  Future<FeedPost?> editPost(String postId, String idempotencyKey, { EditPostBody? editPostBody, }) async {
    final response = await editPostWithHttpInfo(postId, idempotencyKey,  editPostBody: editPostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/people/{userId}/follow' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> followPersonWithHttpInfo(String userId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}/follow'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<PublicProfile?> followPerson(String userId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await followPersonWithHttpInfo(userId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PublicProfile',) as PublicProfile;
    
    }
    return null;
  }

  /// For you (my exam track) or Mates (people I follow and me), newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getFeedWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/feed';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// For you (my exam track) or Mates (people I follow and me), newest first.
  Future<FeedPage?> getFeed() async {
    final response = await getFeedWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPage',) as FeedPage;
    
    }
    return null;
  }

  /// How many follow requests are waiting for me.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getFollowRequestCountWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/follow-requests/count';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// How many follow requests are waiting for me.
  Future<FollowRequestCount?> getFollowRequestCount() async {
    final response = await getFollowRequestCountWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FollowRequestCount',) as FollowRequestCount;
    
    }
    return null;
  }

  /// My bio, whether my account is private, and whether anyone may message me.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMySocialSettingsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/social';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// My bio, whether my account is private, and whether anyone may message me.
  Future<SocialSettings?> getMySocialSettings() async {
    final response = await getMySocialSettingsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SocialSettings',) as SocialSettings;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/posts/{postId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<Response> getPostWithHttpInfo(String postId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<FeedPost?> getPost(String postId,) async {
    final response = await getPostWithHttpInfo(postId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// A learner's public profile: display name, avatar, exam, counts and recent posts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<Response> getPublicProfileWithHttpInfo(String userId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// A learner's public profile: display name, avatar, exam, counts and recent posts.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<PublicProfile?> getPublicProfile(String userId,) async {
    final response = await getPublicProfileWithHttpInfo(userId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PublicProfile',) as PublicProfile;
    
    }
    return null;
  }

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<Response> hideDeskFeedItemWithHttpInfo(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed/hide';

    // ignore: prefer_final_locals
    Object? postBody = deskFeedHideBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<DeskFeedHidden?> hideDeskFeedItem(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    final response = await hideDeskFeedItemWithHttpInfo(idempotencyKey,  deskFeedHideBody: deskFeedHideBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedHidden',) as DeskFeedHidden;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/comments/{commentId}/like' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> likeCommentWithHttpInfo(String commentId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/comments/{commentId}/like'
      .replaceAll('{commentId}', commentId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] commentId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<CommentLikeState?> likeComment(String commentId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await likeCommentWithHttpInfo(commentId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CommentLikeState',) as CommentLikeState;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/like' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> likePostWithHttpInfo(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/like'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<FeedPost?> likePost(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await likePostWithHttpInfo(postId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/posts/{postId}/comments' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<Response> listCommentsWithHttpInfo(String postId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/comments'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  Future<CommentPage?> listComments(String postId,) async {
    final response = await listCommentsWithHttpInfo(postId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CommentPage',) as CommentPage;
    
    }
    return null;
  }

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] kind:
  ///
  /// * [String] trackCode:
  ///
  /// * [String] status:
  ///
  /// * [String] author:
  ///
  /// * [String] q:
  Future<Response> listDeskFeedWithHttpInfo({ String? cursor, int? limit, int? offset, DateTime? from, DateTime? to, String? kind, String? trackCode, String? status, String? author, String? q, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (trackCode != null) {
      queryParams.addAll(_queryParams('', 'trackCode', trackCode));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (author != null) {
      queryParams.addAll(_queryParams('', 'author', author));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] kind:
  ///
  /// * [String] trackCode:
  ///
  /// * [String] status:
  ///
  /// * [String] author:
  ///
  /// * [String] q:
  Future<DeskFeedPage?> listDeskFeed({ String? cursor, int? limit, int? offset, DateTime? from, DateTime? to, String? kind, String? trackCode, String? status, String? author, String? q, }) async {
    final response = await listDeskFeedWithHttpInfo( cursor: cursor, limit: limit, offset: offset, from: from, to: to, kind: kind, trackCode: trackCode, status: status, author: author, q: q, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedPage',) as DeskFeedPage;
    
    }
    return null;
  }

  /// People waiting for me to accept their follow (private account), newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listFollowRequestsWithHttpInfo({ String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/follow-requests';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// People waiting for me to accept their follow (private account), newest first.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<PersonPage?> listFollowRequests({ String? cursor, int? limit, }) async {
    final response = await listFollowRequestsWithHttpInfo( cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PersonPage',) as PersonPage;
    
    }
    return null;
  }

  /// Who follows this learner, newest first, 20 at a time. Display names only. People under 18 never appear.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listFollowersWithHttpInfo(String userId, { String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}/followers'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Who follows this learner, newest first, 20 at a time. Display names only. People under 18 never appear.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<PersonPage?> listFollowers(String userId, { String? cursor, int? limit, }) async {
    final response = await listFollowersWithHttpInfo(userId,  cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PersonPage',) as PersonPage;
    
    }
    return null;
  }

  /// Who this learner follows, newest first, 20 at a time. Display names only. People under 18 never appear.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listFollowingWithHttpInfo(String userId, { String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/{userId}/following'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Who this learner follows, newest first, 20 at a time. Display names only. People under 18 never appear.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<PersonPage?> listFollowing(String userId, { String? cursor, int? limit, }) async {
    final response = await listFollowingWithHttpInfo(userId,  cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PersonPage',) as PersonPage;
    
    }
    return null;
  }

  /// Replies under a top-level comment, oldest first, paged with a cursor. Private accounts' posts only for followers.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] commentId (required):
  Future<Response> listRepliesWithHttpInfo(String commentId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/comments/{commentId}/replies'
      .replaceAll('{commentId}', commentId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Replies under a top-level comment, oldest first, paged with a cursor. Private accounts' posts only for followers.
  ///
  /// Parameters:
  ///
  /// * [String] commentId (required):
  Future<CommentPage?> listReplies(String commentId,) async {
    final response = await listRepliesWithHttpInfo(commentId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CommentPage',) as CommentPage;
    
    }
    return null;
  }

  /// Suggested accounts: real adult accounts, same exam first, never people I follow. Empty when there is no one to suggest.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listSuggestedPeopleWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/people/suggested';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Suggested accounts: real adult accounts, same exam first, never people I follow. Empty when there is no one to suggest.
  Future<PersonPage?> listSuggestedPeople() async {
    final response = await listSuggestedPeopleWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PersonPage',) as PersonPage;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/me/saved-posts' operation and returns the [Response].
  Future<Response> mySavedPostsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/saved-posts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  Future<FeedPage?> mySavedPosts() async {
    final response = await mySavedPostsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPage',) as FeedPage;
    
    }
    return null;
  }

  /// Change my bio or the private-account and message switches. Only the fields sent change.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutSocialSettingsBody] putSocialSettingsBody:
  Future<Response> putMySocialSettingsWithHttpInfo(String idempotencyKey, { PutSocialSettingsBody? putSocialSettingsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/social';

    // ignore: prefer_final_locals
    Object? postBody = putSocialSettingsBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Change my bio or the private-account and message switches. Only the fields sent change.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutSocialSettingsBody] putSocialSettingsBody:
  Future<SocialSettings?> putMySocialSettings(String idempotencyKey, { PutSocialSettingsBody? putSocialSettingsBody, }) async {
    final response = await putMySocialSettingsWithHttpInfo(idempotencyKey,  putSocialSettingsBody: putSocialSettingsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SocialSettings',) as SocialSettings;
    
    }
    return null;
  }

  /// Set my reaction (like, support, love, insightful, funny, sad), change it, or remove it with null.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReactBody] reactBody:
  Future<Response> reactToPostWithHttpInfo(String postId, String idempotencyKey, { ReactBody? reactBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/react'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = reactBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Set my reaction (like, support, love, insightful, funny, sad), change it, or remove it with null.
  ///
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReactBody] reactBody:
  Future<FeedPost?> reactToPost(String postId, String idempotencyKey, { ReactBody? reactBody, }) async {
    final response = await reactToPostWithHttpInfo(postId, idempotencyKey,  reactBody: reactBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Posts that stayed on my screen for at least a second. Counted once per viewer per day; only authors see the totals.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostViewsBody] postViewsBody:
  Future<Response> recordPostViewsWithHttpInfo(String idempotencyKey, { PostViewsBody? postViewsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/views';

    // ignore: prefer_final_locals
    Object? postBody = postViewsBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Posts that stayed on my screen for at least a second. Counted once per viewer per day; only authors see the totals.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostViewsBody] postViewsBody:
  Future<PostViewsRecorded?> recordPostViews(String idempotencyKey, { PostViewsBody? postViewsBody, }) async {
    final response = await recordPostViewsWithHttpInfo(idempotencyKey,  postViewsBody: postViewsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PostViewsRecorded',) as PostViewsRecorded;
    
    }
    return null;
  }

  /// Report a post or comment to Desk Moderation.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportPostBody] reportPostBody:
  Future<Response> reportPostWithHttpInfo(String idempotencyKey, { ReportPostBody? reportPostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/report';

    // ignore: prefer_final_locals
    Object? postBody = reportPostBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Report a post or comment to Desk Moderation.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportPostBody] reportPostBody:
  Future<ReportedResult?> reportPost(String idempotencyKey, { ReportPostBody? reportPostBody, }) async {
    final response = await reportPostWithHttpInfo(idempotencyKey,  reportPostBody: reportPostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReportedResult',) as ReportedResult;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/repost' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> repostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/repost'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<FeedPost?> repost(String postId, String idempotencyKey,) async {
    final response = await repostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/posts/{postId}/save' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<Response> savePostWithHttpInfo(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/save'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody = toggleBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ToggleBody] toggleBody:
  Future<FeedPost?> savePost(String postId, String idempotencyKey, { ToggleBody? toggleBody, }) async {
    final response = await savePostWithHttpInfo(postId, idempotencyKey,  toggleBody: toggleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Find learners by display name and posts by words or exam (at most 20 of each).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  ///
  /// * [String] type:
  Future<Response> searchWithHttpInfo(String q, { String? type, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/search';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'q', q));
    if (type != null) {
      queryParams.addAll(_queryParams('', 'type', type));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Find learners by display name and posts by words or exam (at most 20 of each).
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  ///
  /// * [String] type:
  Future<SearchResult?> search(String q, { String? type, }) async {
    final response = await searchWithHttpInfo(q,  type: type, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SearchResult',) as SearchResult;
    
    }
    return null;
  }

  /// Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SharePostBody] sharePostBody:
  Future<Response> sharePostWithHttpInfo(String idempotencyKey, { SharePostBody? sharePostBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/share';

    // ignore: prefer_final_locals
    Object? postBody = sharePostBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SharePostBody] sharePostBody:
  Future<FeedPost?> sharePost(String idempotencyKey, { SharePostBody? sharePostBody, }) async {
    final response = await sharePostWithHttpInfo(idempotencyKey,  sharePostBody: sharePostBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /v1/posts/{postId}/repost' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> unrepostWithHttpInfo(String postId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/posts/{postId}/repost'
      .replaceAll('{postId}', postId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] postId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<FeedPost?> unrepost(String postId, String idempotencyKey,) async {
    final response = await unrepostWithHttpInfo(postId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FeedPost',) as FeedPost;
    
    }
    return null;
  }
}
