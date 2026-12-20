import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/services/restaurant_lookup_service.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/services/restaurant_map_service.dart';

enum RestaurantResultsView { map, list }

class RestaurantSearchController extends ChangeNotifier {
  RestaurantSearchController({
    RestaurantSearchGateway? searchGateway,
    RestaurantLookupGateway? lookupGateway,
    this.region = SupportedMapRegions.riyadh,
  }) : _searchGateway = searchGateway ?? RestaurantMapService(),
       _lookupGateway = lookupGateway ?? RestaurantLookupService(),
       _ownsSearchGateway = searchGateway == null,
       _ownsLookupGateway = lookupGateway == null;

  final RestaurantSearchGateway _searchGateway;
  final RestaurantLookupGateway _lookupGateway;
  final bool _ownsSearchGateway;
  final bool _ownsLookupGateway;
  final SupportedMapRegion region;

  RestaurantSearchFilters filters = RestaurantSearchFilters();
  RestaurantResultsView resultsView = RestaurantResultsView.map;
  List<RestaurantMapMarker> results = const [];
  List<RestaurantLookupItemDto> priceLevels = const [];
  List<RestaurantLookupItemDto> categories = const [];
  bool isLoading = false;
  bool hasSearchError = false;
  bool needsZoom = false;
  bool isLoadingLookups = false;
  bool hasLookupError = false;
  bool isDiscovering = false;
  bool isLoadingMore = false;
  bool hasMoreError = false;
  int? _nextAfterId;
  SupportedMapBounds? _resultBounds;
  SupportedMapBounds? _searchArea;
  bool _browseWholeCity = false;
  RestaurantResultsView _previousView = RestaurantResultsView.map;
  bool _initialized = false;
  int _requestGeneration = 0;
  SupportedMapBounds? _currentViewport;
  String? _inFlightRequestSignature;
  String? _resultsFilterSignature;
  bool _resultsIncludeListMetadata = false;
  bool _resultsArePaged = false;
  // Changes only for a new search/filter intent, never for viewport refreshes.
  int cameraFitRequestId = 0;
  DateTime? _lastSearch;
  bool get resultsAreStale =>
      _lastSearch != null &&
      DateTime.now().difference(_lastSearch!) >= const Duration(minutes: 2);

  bool get hasCurrentResults =>
      _resultsFilterSignature == filters.cacheSignature;

  bool get hasMore => _nextAfterId != null;
  bool get isAreaSearch => _searchArea != null;
  bool get hasDiscoveryCriteria =>
      filters.isActive || isAreaSearch || _browseWholeCity;
  bool get canSearchThisArea {
    final viewport = _currentViewport;
    final area = _searchArea;
    if (viewport == null) return false;
    if (area == null) return true;
    final latitudeTolerance = area.latitudeSpan * .1;
    final longitudeTolerance = area.longitudeSpan * .1;
    return (area.southwestLatitude - viewport.southwestLatitude).abs() >
            latitudeTolerance ||
        (area.northeastLatitude - viewport.northeastLatitude).abs() >
            latitudeTolerance ||
        (area.southwestLongitude - viewport.southwestLongitude).abs() >
            longitudeTolerance ||
        (area.northeastLongitude - viewport.northeastLongitude).abs() >
            longitudeTolerance;
  }

  bool get shouldFitSearchResults =>
      filters.hasSearchText &&
      !isAreaSearch &&
      (!isDiscovering || resultsView == RestaurantResultsView.map) &&
      _resultsFilterSignature == filters.cacheSignature;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await loadLookups();
  }

  Future<void> loadLookups() async {
    if (isLoadingLookups) return;
    isLoadingLookups = true;
    hasLookupError = false;
    notifyListeners();
    try {
      final values = await Future.wait([
        _lookupGateway.getPriceLevels(),
        _lookupGateway.getCategories(),
      ]);
      priceLevels = values[0];
      categories = values[1];
      hasLookupError = false;
    } catch (_) {
      hasLookupError = true;
    } finally {
      isLoadingLookups = false;
      notifyListeners();
    }
  }

  void beginDiscovery() {
    if (isDiscovering) return;
    _previousView = resultsView;
    isDiscovering = true;
    resultsView = RestaurantResultsView.list;
    _invalidate(clearResults: true);
    notifyListeners();
    if (hasDiscoveryCriteria) unawaited(search(force: true));
  }

  Future<void> endDiscovery() async {
    if (!isDiscovering) return;
    isDiscovering = false;
    _searchArea = null;
    _browseWholeCity = false;
    resultsView = _previousView;
    filters = filters.copyWith(searchText: '');
    _invalidate(clearResults: true);
    notifyListeners();
    await search(force: true);
  }

  Future<void> searchThisArea() async {
    final bounds = _currentViewport;
    if (bounds == null || !canSearchThisArea) return;
    _searchArea = bounds;
    _invalidate(clearResults: true);
    notifyListeners();
    await search(force: true);
  }

  Future<void> searchCity() async {
    if (_searchArea == null) return;
    _searchArea = null;
    _browseWholeCity = true;
    _invalidate(clearResults: true);
    notifyListeners();
    await search(force: true);
  }

  void _invalidate({required bool clearResults}) {
    cameraFitRequestId++;
    _requestGeneration++;
    _inFlightRequestSignature = null;
    _resultsIncludeListMetadata = false;
    _resultBounds = null;
    _nextAfterId = null;
    isLoadingMore = false;
    hasMoreError = false;
    isLoading = false;
    hasSearchError = false;
    needsZoom = false;
    if (clearResults) {
      results = const [];
      _resultsFilterSignature = null;
    }
  }

  Future<void> applyFilters(
    RestaurantSearchFilters value, {
    bool deferSearch = false,
  }) async {
    final changed = value.cacheSignature != filters.cacheSignature;
    filters = value;
    if (changed) {
      _invalidate(clearResults: isDiscovering);
      if (deferSearch && isDiscovering) isLoading = hasDiscoveryCriteria;
    }
    notifyListeners();
    if (!deferSearch && (changed || hasSearchError)) {
      await search(force: true);
    }
  }

  Future<void> loadViewport(SupportedMapBounds bounds) async {
    final wasAreaActionVisible = canSearchThisArea;
    _currentViewport = bounds;
    if (isDiscovering) {
      if (wasAreaActionVisible != canSearchThisArea) notifyListeners();
      return;
    }
    // Named searches cover the whole supported region; moving the camera does
    // not change their results or require another region-wide request.
    if (filters.hasSearchText &&
        _resultsFilterSignature == filters.cacheSignature &&
        !hasSearchError &&
        (resultsView == RestaurantResultsView.map ||
            _resultsIncludeListMetadata)) {
      return;
    }
    await search(force: true);
  }

  void refreshAfterReview() {
    _inFlightRequestSignature = null;
    unawaited(search(force: true));
  }

  Future<void> search({bool force = false}) async {
    if (isDiscovering && !hasDiscoveryCriteria) {
      if (isLoading) {
        isLoading = false;
        notifyListeners();
      }
      return;
    }
    final searchBounds = isDiscovering
        ? _searchArea ?? region.bounds
        : filters.hasSearchText
        ? region.bounds
        : _currentViewport;
    if (searchBounds == null) return;
    final includeListMetadata = resultsView == RestaurantResultsView.list;
    final gateway = _searchGateway;
    final paged =
        (isDiscovering || includeListMetadata) &&
            gateway is RestaurantPagedSearchGateway
        ? gateway as RestaurantPagedSearchGateway
        : null;
    final requestSignature = [
      filters.cacheSignature,
      paged != null
          ? 'page'
          : includeListMetadata
          ? 'summary'
          : 'marker',
      searchBounds.southwestLatitude,
      searchBounds.southwestLongitude,
      searchBounds.northeastLatitude,
      searchBounds.northeastLongitude,
    ].join('|');
    if (isLoading && requestSignature == _inFlightRequestSignature) return;
    if (isLoading && !force) return;
    final requestGeneration = ++_requestGeneration;
    _inFlightRequestSignature = requestSignature;
    isLoading = true;
    _nextAfterId = null;
    isLoadingMore = false;
    hasMoreError = false;
    hasSearchError = false;
    needsZoom = false;
    notifyListeners();
    try {
      final page = paged == null
          ? RestaurantSearchPage(
              items: await gateway.loadViewport(
                filters,
                searchBounds,
                cacheExtent: region.bounds,
                includeListMetadata: includeListMetadata || isDiscovering,
              ),
              nextAfterId: null,
            )
          : await paged.loadSearchPage(filters, searchBounds);
      if (requestGeneration != _requestGeneration) return;
      _lastSearch = DateTime.now();
      results = _mergeResults(const [], page.items);
      _resultsFilterSignature = filters.cacheSignature;
      _resultsIncludeListMetadata = includeListMetadata || paged != null;
      _resultsArePaged = paged != null;
      _nextAfterId = page.nextAfterId;
      _resultBounds = searchBounds;
      hasSearchError = false;
    } catch (error) {
      if (requestGeneration != _requestGeneration) return;
      needsZoom = error is MapDensityException;
      hasSearchError = true;
    } finally {
      if (requestGeneration == _requestGeneration) {
        _inFlightRequestSignature = null;
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    final gateway = _searchGateway;
    final cursor = _nextAfterId;
    final bounds = _resultBounds;
    if (gateway is! RestaurantPagedSearchGateway ||
        cursor == null ||
        bounds == null ||
        isLoading ||
        isLoadingMore) {
      return;
    }
    final generation = _requestGeneration;
    isLoadingMore = true;
    hasMoreError = false;
    notifyListeners();
    try {
      final page = await (gateway as RestaurantPagedSearchGateway)
          .loadSearchPage(filters, bounds, afterId: cursor);
      if (generation != _requestGeneration) return;
      final next = page.nextAfterId;
      if (next != null && next <= cursor) {
        throw StateError('Invalid search cursor');
      }
      results = _mergeResults(results, page.items);
      _nextAfterId = next;
    } catch (_) {
      if (generation == _requestGeneration) hasMoreError = true;
    } finally {
      if (generation == _requestGeneration) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  List<RestaurantMapMarker> _mergeResults(
    List<RestaurantMapMarker> previous,
    List<RestaurantMapMarker> incoming,
  ) => {
    for (final venue in previous) venue.markerId: venue,
    for (final venue in incoming)
      if (!filters.hasThurayaStar || venue.hasThurayaStar)
        venue.markerId: venue,
  }.values.toList(growable: false);

  Future<void> clearAll() => applyFilters(RestaurantSearchFilters());

  void setResultsView(RestaurantResultsView value) {
    if (resultsView == value) return;
    resultsView = value;
    notifyListeners();
    if (isDiscovering) return;
    if (value == RestaurantResultsView.map &&
        (_resultsArePaged ||
            (isLoading && _searchGateway is RestaurantPagedSearchGateway))) {
      unawaited(search(force: true));
      return;
    }
    if (value == RestaurantResultsView.list &&
        !_resultsIncludeListMetadata &&
        _currentViewport != null) {
      unawaited(search(force: true));
    }
  }

  RestaurantLookupItemDto? priceLevelById(int id) {
    for (final item in priceLevels) {
      if (item.id == id) return item;
    }
    return null;
  }

  RestaurantLookupItemDto? categoryById(int id) {
    for (final item in categories) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  void dispose() {
    _requestGeneration++;
    if (_ownsSearchGateway && _searchGateway is RestaurantMapService) {
      _searchGateway.close();
    }
    if (_ownsLookupGateway && _lookupGateway is RestaurantLookupService) {
      _lookupGateway.close();
    }
    super.dispose();
  }
}
