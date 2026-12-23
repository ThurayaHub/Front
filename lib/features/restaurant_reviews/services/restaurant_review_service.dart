import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/home/services/restaurant_map_session_cache.dart';
import 'package:thuraya/features/restaurants/models/restaurant_review.dart';

class RestaurantReviewService {
  RestaurantReviewService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient(),
      _ownsApiClient = apiClient == null;

  final ApiClient _apiClient;
  final bool _ownsApiClient;

  static const maximumPhotos = 3;
  static const maximumPhotoBytes = 5 * 1024 * 1024;

  Map<String, String> _query(int? branchId) => {
    if (branchId != null) 'branchId': '$branchId',
  };

  // Older servers silently ignore unknown query parameters. Fail closed before sending media or a rating.
  Future<void> _checkSupport(int? branchId) async {
    if (branchId == null) return;
    final data = await _apiClient.getResultData(
      '/api/v2/restaurants/capabilities',
    );
    if (data is! Map || data['branchReviews'] != true) {
      throw const ApiException('Branch reviews are unavailable.');
    }
  }

  Future<List<RestaurantReview>> getReviews(
    int restaurantId, {
    int? branchId,
  }) async {
    final data = await _apiClient.getResultData(
      '/api/restaurants/$restaurantId/user-reviews',
      queryParameters: _query(branchId),
    );
    if (data is! List ||
        (branchId != null &&
            data.any(
              (item) =>
                  item is! Map ||
                  item['branchId'] != branchId ||
                  item['restaurantId'] != restaurantId,
            ))) {
      throw const ApiException('The restaurant reviews response is invalid.');
    }

    try {
      return data
          .map(
            (review) => RestaurantReview.fromJson(
              Map<String, dynamic>.from(review as Map),
            ),
          )
          .toList(growable: false);
    } on Object catch (error) {
      if (error is ApiException) rethrow;
      throw const ApiException('The restaurant reviews response is invalid.');
    }
  }

  Future<bool> createReview({
    bool allowAiModeration = false,
    required int restaurantId,
    int? branchId,
    required int stars,
    required String comment,
  }) async {
    await _checkSupport(branchId);
    final normalizedComment = comment.trim();
    final result = await _apiClient.postResultData(
      '/api/restaurants/$restaurantId/user-reviews',
      queryParameters: _query(branchId),
      body: <String, Object?>{
        'stars': stars,
        if (allowAiModeration) 'allowAiModeration': true,
        'comment': normalizedComment.isEmpty ? null : normalizedComment,
      },
    );
    RestaurantMapSessionCache.invalidate();
    return result is Map && result["isPublished"] == true;
  }

  Future<bool> updateReview({
    bool allowAiModeration = false,
    required int restaurantId,
    int? branchId,
    required int reviewId,
    required int stars,
    required String comment,
  }) async {
    await _checkSupport(branchId);
    final normalizedComment = comment.trim();
    final result = await _apiClient.putResultData(
      '/api/restaurants/$restaurantId/user-reviews/$reviewId',
      queryParameters: _query(branchId),
      body: {
        'stars': stars,
        if (allowAiModeration) 'allowAiModeration': true,
        'comment': normalizedComment.isEmpty ? null : normalizedComment,
      },
    );
    RestaurantMapSessionCache.invalidate();
    return result is Map && result["isPublished"] == true;
  }

  Future<bool> createReviewWithPhotos({
    bool allowAiModeration = false,
    required int restaurantId,
    int? branchId,
    required int stars,
    required String comment,
    required List<XFile> photos,
  }) async {
    if (photos.length > maximumPhotos) {
      throw const ApiException('A review can contain up to three photos.');
    }
    final attachments = await Future.wait(
      photos.map((photo) async {
        final length = await photo.length();
        if (length == 0 || length > maximumPhotoBytes) {
          throw const ApiException('The review photo size is invalid.');
        }
        return (name: photo.name, bytes: await photo.readAsBytes());
      }),
    );
    await _checkSupport(branchId);
    final normalizedComment = comment.trim();
    final result = await _apiClient.postMultipartResultData(
      '/api/restaurants/$restaurantId/user-reviews/with-photos',
      queryParameters: _query(branchId),
      timeout: const Duration(seconds: 45),
      fields: {
        'stars': stars.toString(),
        if (allowAiModeration) 'allowAiModeration': 'true',
        if (normalizedComment.isNotEmpty) 'comment': normalizedComment,
      },
      files: () => [
        for (final photo in attachments)
          http.MultipartFile.fromBytes(
            'photos',
            photo.bytes,
            filename: photo.name.trim().isEmpty ? 'review-photo' : photo.name,
          ),
      ],
    );
    RestaurantMapSessionCache.invalidate();
    return result is Map && result["isPublished"] == true;
  }

  void close() {
    if (_ownsApiClient) {
      _apiClient.close();
    }
  }
}
