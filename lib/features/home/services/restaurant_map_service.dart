import 'package:flutter/foundation.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/home/models/restaurant_map_bounds.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/services/restaurant_map_session_cache.dart';

class MapDensityException implements Exception {
  const MapDensityException();
}

abstract interface class RestaurantSearchGateway {
  Future<List<RestaurantMapMarker>> loadViewport(
    RestaurantSearchFilters filters,
    SupportedMapBounds visibleBounds, {
    required SupportedMapBounds cacheExtent,
    required bool includeListMetadata,
  });
}

abstract interface class RestaurantPagedSearchGateway {
  Future<RestaurantSearchPage> loadSearchPage(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    int? afterId,
  });
}

class RestaurantMapService
    implements RestaurantSearchGateway, RestaurantPagedSearchGateway {
  RestaurantMapService({
    ApiClient? apiClient,
    RestaurantMapSessionCache? sessionCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _ownsApiClient = apiClient == null,
       _sessionCache = sessionCache ?? RestaurantMapSessionCache(),
       _ownsSessionCache = sessionCache == null;

  static const int markerLimit = 500;

  final ApiClient _apiClient;
  final bool _ownsApiClient;
  final RestaurantMapSessionCache _sessionCache;
  final bool _ownsSessionCache;
  bool _hasPagedSummaries = true;

  @override
  Future<RestaurantSearchPage> loadSearchPage(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    int? afterId,
  }) async {
    const pageSize = 24;
    final body = filters.toJson(bounds, limit: pageSize);
    body['hasThurayaStar'] = filters.hasThurayaStar;
    if (afterId != null) body['afterId'] = afterId;
    if (_hasPagedSummaries) {
      try {
        final data = await _apiClient.postResultData(
          '/api/v2/restaurants/search/page',
          body: body,
        );
        return RestaurantSearchPage.fromData(data);
      } on ApiException catch (error) {
        if (error.statusCode != 404) rethrow;
        _hasPagedSummaries = false;
      }
    }

    // Keep cursor pagination available while the backend is being upgraded.
    final data = await _apiClient.postResultData(
      '/api/v2/restaurants/map/search',
      body: body,
    );
    final page = RestaurantSearchPage.fromData(data);
    if (!filters.hasThurayaStar) return page;
    return RestaurantSearchPage(
      items: page.items.where((item) => item.hasThurayaStar).toList(),
      nextAfterId: page.nextAfterId,
    );
  }

  @override
  Future<List<RestaurantMapMarker>> loadViewport(
    RestaurantSearchFilters filters,
    SupportedMapBounds visibleBounds, {
    required SupportedMapBounds cacheExtent,
    required bool includeListMetadata,
  }) {
    final serverFilters = filters.copyWith(hasThurayaStar: false);
    Future<List<RestaurantMapMarker>> load({required bool summaries}) =>
        _sessionCache.load(
          visibleBounds: visibleBounds,
          cacheExtent: cacheExtent,
          resultSignature: [
            summaries ? 'summary' : 'marker',
            serverFilters.cacheSignature,
          ].join('|'),
          loader: (bounds) => summaries
              ? search(serverFilters, bounds)
              : _loadAllMapMarkers(serverFilters, bounds),
        );

    if (!filters.hasThurayaStar || !includeListMetadata) {
      return load(summaries: includeListMetadata);
    }

    // Paginated markers supply complete award membership. Venue summaries can
    // enrich the venues present in the existing summary endpoint's result cap.
    return Future.wait([load(summaries: false), load(summaries: true)]).then((
      loaded,
    ) {
      final awards = {
        for (final venue in loaded[0])
          if (venue.hasThurayaStar) venue.markerId: venue,
      };
      return [
        for (final summary in loaded[1])
          if (summary.hasThurayaStar && awards.remove(summary.markerId) != null)
            summary,
        ...awards.values,
      ];
    });
  }

  Future<List<RestaurantMapMarker>> getMarkers(SupportedMapBounds bounds) =>
      _loadAllMapMarkers(RestaurantSearchFilters(), bounds);

  Future<List<RestaurantMapMarker>> _loadAllMapMarkers(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds,
  ) async {
    const maximumPages = 20;
    final markersById = <int, RestaurantMapMarker>{};
    int? afterId;
    for (var pageNumber = 1; pageNumber <= maximumPages; pageNumber++) {
      final stopwatch = Stopwatch()..start();
      final page = filters.hasServerCriteria
          ? await _getFilteredMapPage(filters, bounds, afterId: afterId)
          : await _getMapPage(bounds, afterId: afterId);
      stopwatch.stop();
      for (final marker in page.items) {
        markersById[marker.markerId] = marker;
      }
      if (kDebugMode) {
        debugPrint(
          '[restaurant-map] API page received; page=$pageNumber; '
          'resultCount=${page.items.length}; '
          'durationMs=${stopwatch.elapsedMilliseconds}',
        );
      }
      final nextAfterId = page.nextAfterId;
      if (nextAfterId == null) {
        return markersById.values.toList(growable: false);
      }
      if (nextAfterId <= (afterId ?? 0)) {
        throw const ApiException('The restaurant map page cursor is invalid.');
      }
      afterId = nextAfterId;
    }
    throw const MapDensityException();
  }

  Future<RestaurantSearchPage> _getMapPage(
    SupportedMapBounds bounds, {
    int? afterId,
  }) async {
    final data = await _apiClient.getResultData(
      '/api/v2/restaurants/map',
      queryParameters: RestaurantMapBounds(
        north: bounds.northeastLatitude,
        south: bounds.southwestLatitude,
        east: bounds.northeastLongitude,
        west: bounds.southwestLongitude,
      ).toQueryParameters(limit: markerLimit, afterId: afterId),
    );
    return RestaurantSearchPage.fromData(data);
  }

  Future<RestaurantSearchPage> _getFilteredMapPage(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    int? afterId,
  }) async {
    final body = filters.toJson(bounds, limit: markerLimit);
    if (afterId != null) body['afterId'] = afterId;
    try {
      final data = await _apiClient.postResultData(
        '/api/v2/restaurants/map/search',
        body: body,
      );
      return RestaurantSearchPage.fromData(data);
    } on ApiException catch (error) {
      // Keeps the app usable while frontend and backend releases overlap.
      if (error.statusCode != 404 || afterId != null) rethrow;
      final legacyData = await _apiClient.postResultData(
        '/api/v2/restaurants/search',
        body: body,
      );
      return RestaurantSearchPage.fromData(legacyData);
    }
  }

  Future<List<RestaurantMapMarker>> search(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds,
  ) => _search(filters, bounds, limit: 500);

  Future<List<RestaurantMapMarker>> _search(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    required int limit,
  }) async {
    final data = await _apiClient.postResultData(
      '/api/v2/restaurants/search',
      body: filters.toJson(bounds, limit: limit),
    );
    if (data is! List) {
      throw const ApiException('The restaurant search response is invalid.');
    }

    return data
        .map(
          (restaurant) => RestaurantMapMarker.fromJson(
            Map<String, dynamic>.from(restaurant as Map),
          ),
        )
        .toList(growable: false);
  }

  void close() {
    if (_ownsSessionCache) {
      _sessionCache.clear();
    }
    if (_ownsApiClient) {
      _apiClient.close();
    }
  }
}

class RestaurantSearchPage {
  const RestaurantSearchPage({required this.items, required this.nextAfterId});

  final List<RestaurantMapMarker> items;
  final int? nextAfterId;

  factory RestaurantSearchPage.fromData(Object? data) {
    final Object? rawItems;
    final int? nextAfterId;
    if (data is List) {
      rawItems = data;
      nextAfterId = null;
    } else if (data is Map) {
      rawItems = data['items'];
      nextAfterId = ((data['nextAfterBranchId'] ?? data['nextAfterId']) as num?)
          ?.toInt();
    } else {
      throw const ApiException('The restaurant marker response is invalid.');
    }
    if (rawItems is! List) {
      throw const ApiException('The restaurant marker response is invalid.');
    }
    return RestaurantSearchPage(
      items: rawItems
          .map(
            (marker) => RestaurantMapMarker.fromJson(
              Map<String, dynamic>.from(marker as Map),
            ),
          )
          .toList(growable: false),
      nextAfterId: nextAfterId,
    );
  }
}
