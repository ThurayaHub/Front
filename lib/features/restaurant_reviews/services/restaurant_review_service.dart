import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/restaurants/models/restaurant_review.dart';

class RestaurantReviewService {
  RestaurantReviewService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient(),
      _ownsApiClient = apiClient == null;

  final ApiClient _apiClient;
  final bool _ownsApiClient;

  static const maximumPhotos = 3;
  static const maximumPhotoBytes = 5 * 1024 * 1024;

  Future<List<RestaurantReview>> getReviews(int restaurantId) async {
    final data = await _apiClient.getResultData(
      '/api/restaurants/$restaurantId/user-reviews',
    );
    if (data is! List) {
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

  Future<void> createReview({
    required int restaurantId,
    required int stars,
    required String comment,
  }) async {
    final normalizedComment = comment.trim();
    await _apiClient.postResultData(
      '/api/restaurants/$restaurantId/user-reviews',
      body: <String, Object?>{
        'stars': stars,
        'comment': normalizedComment.isEmpty ? null : normalizedComment,
      },
    );
  }

  Future<void> updateReview({
    required int restaurantId,
    required int reviewId,
    required int stars,
    required String comment,
  }) async {
    final normalizedComment = comment.trim();
    await _apiClient.putResultData(
      '/api/restaurants/$restaurantId/user-reviews/$reviewId',
      body: {
        'stars': stars,
        'comment': normalizedComment.isEmpty ? null : normalizedComment,
      },
    );
  }

  Future<void> createReviewWithPhotos({
    required int restaurantId,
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
    final normalizedComment = comment.trim();
    await _apiClient.postMultipartResultData(
      '/api/restaurants/$restaurantId/user-reviews/with-photos',
      timeout: const Duration(seconds: 45),
      fields: {
        'stars': stars.toString(),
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
  }

  void close() {
    if (_ownsApiClient) {
      _apiClient.close();
    }
  }
}
