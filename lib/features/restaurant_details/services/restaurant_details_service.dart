import 'dart:async';

import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';

class RestaurantDetailsService {
  RestaurantDetailsService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient(),
      _ownsApiClient = apiClient == null;

  // A map preview may remain mounted underneath details for another branch.
  static final _favorites = StreamController<RestaurantFavoriteDto>.broadcast();
  static Stream<RestaurantFavoriteDto> get favoriteChanges => _favorites.stream;

  final ApiClient _apiClient;
  final bool _ownsApiClient;

  Future<RestaurantDetailsDto> getDetails(
    int restaurantId, {
    int? branchId,
  }) async {
    final data = await _apiClient.getResultData(
      '/api/v2/restaurants/$restaurantId',
      queryParameters: {if (branchId != null) 'branchId': '$branchId'},
    );
    if (data is! Map ||
        data['id'] != restaurantId ||
        (branchId != null &&
            (data['branch'] is! Map || data['branch']['id'] != branchId))) {
      throw const ApiException('The restaurant details response is invalid.');
    }
    return RestaurantDetailsDto.fromJson(Map<String, dynamic>.from(data));
  }

  Future<RestaurantDetailsDto> selectBranch(
    RestaurantDetailsDto current,
    int branchId,
  ) async {
    if (current.sharedRevision == null) {
      return getDetails(current.id, branchId: branchId);
    }
    final response = await _apiClient.getResultData(
      '/api/v2/restaurants/${current.id}/branches/$branchId',
    );
    if (response is! Map ||
        response['branch'] is! Map ||
        response['branch']['id'] != branchId ||
        response['branch']['restaurantId'] != current.id) {
      throw const ApiException('Invalid branch response.');
    }
    if (response['sharedRevision'] != current.sharedRevision) {
      return getDetails(current.id, branchId: branchId);
    }
    return current.withBranch(Map<String, dynamic>.from(response));
  }

  Future<RestaurantFavoriteDto> setFavorite(
    int restaurantId, {
    required bool isFavorite,
  }) async {
    final path = '/api/restaurants/$restaurantId/favorite';
    final data = isFavorite
        ? await _apiClient.postResultData(path)
        : await _apiClient.deleteResultData(path);
    if (data is! Map) {
      throw const ApiException('The restaurant favorite response is invalid.');
    }

    final favorite = RestaurantFavoriteDto.fromJson(
      Map<String, dynamic>.from(data),
    );
    if (favorite.restaurantId != restaurantId) {
      throw const ApiException('The restaurant favorite response is invalid.');
    }
    _favorites.add(favorite);
    return favorite;
  }

  void close() {
    if (_ownsApiClient) {
      _apiClient.close();
    }
  }
}
