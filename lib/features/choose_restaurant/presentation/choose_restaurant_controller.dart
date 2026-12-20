import 'package:flutter/foundation.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/choose_restaurant/models/choose_restaurant_dto.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/services/choose_restaurant_service.dart';
import 'package:thuraya/features/choose_restaurant/services/restaurant_lookup_service.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';

enum ChooseLookupStatus { idle, loading, ready, error }

enum RecommendationStatus { idle, loading, success, noMatch, error }

typedef RestaurantDetailsLoader =
    Future<RestaurantDetailsDto> Function(int restaurantId);

class ChooseRestaurantController extends ChangeNotifier {
  ChooseRestaurantController({
    RestaurantLookupGateway? lookupGateway,
    ChooseRestaurantGateway? chooseGateway,
    RestaurantDetailsLoader? detailsLoader,
  }) {
    if (lookupGateway == null) {
      final service = RestaurantLookupService();
      _lookupGateway = service;
      _ownedLookupService = service;
    } else {
      _lookupGateway = lookupGateway;
    }

    if (chooseGateway == null) {
      final service = ChooseRestaurantService();
      _chooseGateway = service;
      _ownedChooseService = service;
    } else {
      _chooseGateway = chooseGateway;
    }

    if (detailsLoader == null) {
      final service = RestaurantDetailsService();
      _detailsLoader = service.getDetails;
      _ownedDetailsService = service;
    } else {
      _detailsLoader = detailsLoader;
    }
  }

  late final RestaurantLookupGateway _lookupGateway;
  late final ChooseRestaurantGateway _chooseGateway;
  late final RestaurantDetailsLoader _detailsLoader;
  RestaurantLookupService? _ownedLookupService;
  ChooseRestaurantService? _ownedChooseService;
  RestaurantDetailsService? _ownedDetailsService;
  bool _disposed = false;
  int _recommendationGeneration = 0;

  ChooseLookupStatus lookupStatus = ChooseLookupStatus.idle;
  RecommendationStatus recommendationStatus = RecommendationStatus.idle;
  List<RestaurantLookupItemDto> priceLevels = const [];
  List<RestaurantLookupItemDto> categories = const [];
  List<NeighborhoodLookupDto> neighborhoods = const [];
  final Set<int> selectedPriceLevelIds = {};
  final Set<int> selectedCategoryIds = {};
  final Set<int> selectedNeighborhoodIds = {};
  String neighborhoodQuery = '';
  ChooseRestaurantRecommendation? recommendation;
  ChooseRestaurantRequest? lastRequest;

  List<NeighborhoodLookupDto> get filteredNeighborhoods {
    final query = neighborhoodQuery.trim();
    if (query.isEmpty) return neighborhoods;
    return neighborhoods
        .where((neighborhood) => neighborhood.matches(query))
        .toList(growable: false);
  }

  Future<void> initialize() async {
    if (lookupStatus == ChooseLookupStatus.loading ||
        lookupStatus == ChooseLookupStatus.ready) {
      return;
    }
    lookupStatus = ChooseLookupStatus.loading;
    _notify();
    try {
      final values = await Future.wait<Object>([
        _lookupGateway.getPriceLevels(),
        _lookupGateway.getCategories(),
        _lookupGateway.getNeighborhoods(),
      ]);
      if (_disposed) return;
      priceLevels = values[0] as List<RestaurantLookupItemDto>;
      categories = values[1] as List<RestaurantLookupItemDto>;
      neighborhoods = values[2] as List<NeighborhoodLookupDto>;
      lookupStatus = ChooseLookupStatus.ready;
    } catch (_) {
      if (_disposed) return;
      lookupStatus = ChooseLookupStatus.error;
    }
    _notify();
  }

  void togglePriceLevel(int id) {
    _toggle(selectedPriceLevelIds, id);
  }

  void toggleCategory(int id) {
    _toggle(selectedCategoryIds, id);
  }

  void toggleNeighborhood(int id) {
    _toggle(selectedNeighborhoodIds, id);
  }

  void useAllNeighborhoods() {
    if (selectedNeighborhoodIds.isEmpty) return;
    selectedNeighborhoodIds.clear();
    dismissRecommendation();
  }

  void updateNeighborhoodQuery(String value) {
    neighborhoodQuery = value;
    _notify();
  }

  Future<void> requestRecommendation() async {
    if (recommendationStatus == RecommendationStatus.loading) return;
    final generation = ++_recommendationGeneration;
    final request = ChooseRestaurantRequest(
      priceLevelIds: _sorted(selectedPriceLevelIds),
      categoryIds: _sorted(selectedCategoryIds),
      neighborhoodIds: _sorted(selectedNeighborhoodIds),
    );
    lastRequest = request;
    recommendation = null;
    recommendationStatus = RecommendationStatus.loading;
    _notify();

    final ChooseRestaurantResponseDto selection;
    try {
      selection = await _chooseGateway.choose(request);
      if (selection.id <= 0 ||
          (selection.name.trim().isEmpty &&
              (selection.nameArabic ?? '').trim().isEmpty)) {
        throw const FormatException('Invalid restaurant selection');
      }
    } on ApiException catch (error) {
      if (_disposed || generation != _recommendationGeneration) return;
      recommendationStatus = error.statusCode == 404
          ? RecommendationStatus.noMatch
          : RecommendationStatus.error;
      _notify();
      return;
    } catch (_) {
      if (_disposed || generation != _recommendationGeneration) return;
      recommendationStatus = RecommendationStatus.error;
      _notify();
      return;
    }
    if (_disposed || generation != _recommendationGeneration) return;
    recommendation = ChooseRestaurantRecommendation(selection: selection);
    recommendationStatus = RecommendationStatus.success;
    _notify();
    try {
      final details = _ownedDetailsService == null
          ? await _detailsLoader(selection.id)
          : await _ownedDetailsService!.getDetails(
              selection.id,
              branchId: selection.branch?.id,
            );
      if (_disposed || generation != _recommendationGeneration) return;
      if (details.id != selection.id ||
          details.branch?.id != selection.branch?.id) {
        return;
      }
      recommendation = ChooseRestaurantRecommendation(
        selection: selection,
        details: details,
      );
      _notify();
    } catch (_) {
      // The confirmed selection already contains enough to display the result.
    }
  }

  void dismissRecommendation() {
    _recommendationGeneration++;
    recommendation = null;
    recommendationStatus = RecommendationStatus.idle;
    _notify();
  }

  void resetPreferences() {
    selectedPriceLevelIds.clear();
    selectedCategoryIds.clear();
    selectedNeighborhoodIds.clear();
    dismissRecommendation();
  }

  void _toggle(Set<int> selection, int id) {
    if (!selection.remove(id)) selection.add(id);
    dismissRecommendation();
  }

  List<int> _sorted(Set<int> values) => values.toList()..sort();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _recommendationGeneration++;
    _ownedLookupService?.close();
    _ownedChooseService?.close();
    _ownedDetailsService?.close();
    super.dispose();
  }
}
