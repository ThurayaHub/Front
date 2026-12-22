import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/services/restaurant_lookup_service.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/presentation/home_page.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/thuraya_map.dart';
import 'package:thuraya/features/home/services/restaurant_map_service.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

import '../../../fixtures/restaurant_details_fixture.dart';

import '../map_style_setup.dart';

void main() {
  prepareArabicMapStyle();
  TestWidgetsFlutterBinding.ensureInitialized();

  const mapChannel = MethodChannel('plugins.flutter.io/maplibre_gl_0');
  late MapLibrePlatform Function() previousMapPlatformFactory;

  setUp(() async {
    previousMapPlatformFactory = MapLibrePlatform.createInstance;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapChannel, (_) async => null);
    final platform = MapLibreMethodChannel();
    await platform.initPlatform(0);
    MapLibrePlatform.createInstance = () => platform;
  });

  tearDown(() {
    MapLibrePlatform.createInstance = previousMapPlatformFactory;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapChannel, null);
  });

  testWidgets(
    'applies optional filters and keeps Map/List results synchronized',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final search = _PageSearchGateway();
      final controller = RestaurantSearchController(
        searchGateway: search,
        lookupGateway: const _PageLookupGateway(),
      );
      addTearDown(controller.dispose);
      await controller.loadViewport(_viewport);

      await tester.pumpWidget(_TestApp(controller: controller));
      await tester.pumpAndSettle();
      // Browsing shows no count, only the floating Map/List button.
      expect(find.text('مطعم واحد'), findsNothing);
      expect(find.byKey(const ValueKey('results-list-view')), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('home-search-input')),
        'برجر',
      );
      await tester.tap(find.byKey(const ValueKey('home-filter')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('restaurant-filter-sheet')),
        findsOneWidget,
      );

      expect(find.text('الفلاتر'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('restaurant-filter-sheet')),
          matching: find.byType(TextField),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('filter-price-2')));
      await tester.tap(find.byKey(const ValueKey('filter-price-3')));
      await tester.tap(find.byKey(const ValueKey('filter-category-6')));
      await tester.tap(find.byKey(const ValueKey('filter-category-8')));
      await tester.tap(find.byKey(const ValueKey('filter-rating-4')));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('filter-thuraya-rating')),
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('restaurant-filter-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(const ValueKey('filter-thuraya-rating')));
      await tester.tap(find.byKey(const ValueKey('filter-show-results')));
      await tester.pumpAndSettle();

      final filters = search.requests.last;
      expect(filters.searchText, 'برجر');
      expect(filters.priceLevelIds, {2, 3});
      expect(filters.categoryIds, {6, 8});
      expect(filters.minimumUserRating, 4);
      expect(filters.hasThurayaRating, isTrue);
      expect(find.text('6'), findsOneWidget);

      expect(controller.resultsView, RestaurantResultsView.list);
      expect(find.byKey(const ValueKey('restaurant-result-9')), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      // The category average replaces the older Thuraya score of 4.0.
      expect(find.text('3.8'), findsOneWidget);
      expect(find.text('4.0'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('restaurant-result-9')));
      await tester.pumpAndSettle();
      expect(find.text('details-9'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('restaurant-result-9')), findsOneWidget);
      expect(controller.resultsView, RestaurantResultsView.list);
      expect(controller.filters, filters);

      await tester.tap(find.byKey(const ValueKey('results-map-view')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-map')), findsOneWidget);
      expect(controller.filters, filters);

      final priceChip = find.byKey(const ValueKey('active-price-2'));
      await tester.tap(
        find.descendant(
          of: priceChip,
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.filters.priceLevelIds, {3});
      expect(controller.filters.searchText, 'برجر');
      expect(search.requests.last.priceLevelIds, {3});

      await tester.tap(find.byKey(const ValueKey('home-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('filter-clear-all')));
      await tester.tap(find.byKey(const ValueKey('filter-show-results')));
      await tester.pumpAndSettle();
      expect(controller.filters.hasFilters, isFalse);
      expect(controller.filters.searchText, 'برجر');
      expect(find.byKey(const ValueKey('home-filter-badge')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('home-search-clear')));
      await tester.pumpAndSettle();
      expect(controller.filters.isActive, isFalse);
    },
  );

  testWidgets('supports English text and explains empty results in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final search = _PageSearchGateway();
    final controller = RestaurantSearchController(
      searchGateway: search,
      lookupGateway: const _PageLookupGateway(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    await tester.pumpWidget(_TestApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('home-search-input')),
      'burger',
    );
    await tester.tap(find.byKey(const ValueKey('home-search-submit')));
    await tester.pumpAndSettle();
    expect(search.requests.last.searchText, 'burger');

    await tester.enterText(
      find.byKey(const ValueKey('home-search-input')),
      '__empty__',
    );
    await tester.tap(find.byKey(const ValueKey('home-search-submit')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('restaurant-search-empty')),
      findsOneWidget,
    );
    expect(find.text('لا توجد مطاعم تطابق بحثك.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter has a 48-pixel usable target and opens in one tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = RestaurantSearchController(
      searchGateway: _PageSearchGateway(),
      lookupGateway: const _PageLookupGateway(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    await tester.pumpWidget(_TestApp(controller: controller));
    await tester.pumpAndSettle();

    final filter = find.byKey(const ValueKey('home-filter'));
    expect(filter, findsOneWidget);
    expect(tester.getSize(filter), const Size.square(48));
    expect(tester.widget<IconButton>(filter).onPressed, isNotNull);

    await tester.tap(filter);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('restaurant-filter-sheet')),
      findsOneWidget,
    );
  });

  testWidgets('retries a first-page error without clearing the search', (
    tester,
  ) async {
    final search = _PageSearchGateway()..failNextPage = true;
    final controller = RestaurantSearchController(
      searchGateway: search,
      lookupGateway: const _PageLookupGateway(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    await tester.pumpWidget(_TestApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('home-search-input')),
      'burger',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    final error = find.byKey(const ValueKey('restaurant-search-error'));
    expect(error, findsOneWidget);
    await tester.tap(
      find.descendant(
        of: error,
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(error, findsNothing);
    expect(controller.filters.searchText, 'burger');
    expect(find.byKey(const ValueKey('restaurant-result-9')), findsOneWidget);
  });

  testWidgets('search button submits once and shows region-wide matches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final search = _PageSearchGateway();
    final controller = RestaurantSearchController(
      searchGateway: search,
      lookupGateway: const _PageLookupGateway(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    await tester.pumpWidget(_TestApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('home-search-input')),
      'ثريا',
    );
    final searchButton = find.byKey(const ValueKey('home-search-submit'));
    expect(searchButton, findsOneWidget);
    expect(tester.getSize(searchButton), const Size.square(48));
    expect(tester.widget<IconButton>(searchButton).onPressed, isNotNull);

    final requestsBeforeTap = search.requests.length;
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(search.requests, hasLength(requestsBeforeTap + 1));
    expect(search.requests.last.searchText, 'ثريا');
    final requestedBounds = search.requestedBounds.last;
    expect(
      requestedBounds.southwestLatitude,
      SupportedMapRegions.riyadh.bounds.southwestLatitude,
    );
    expect(
      requestedBounds.southwestLongitude,
      SupportedMapRegions.riyadh.bounds.southwestLongitude,
    );
    expect(
      requestedBounds.northeastLatitude,
      SupportedMapRegions.riyadh.bounds.northeastLatitude,
    );
    expect(
      requestedBounds.northeastLongitude,
      SupportedMapRegions.riyadh.bounds.northeastLongitude,
    );

    await tester.tap(find.byKey(const ValueKey('results-map-view')));
    await tester.pumpAndSettle();
    final map = tester.widget<ThurayaMap>(
      find.ancestor(
        of: find.byKey(const ValueKey('home-map')),
        matching: find.byType(ThurayaMap),
      ),
    );
    expect(map.restaurants, const [_thurayaRestaurant]);
    expect(map.fitRestaurants, isTrue);
  });

  testWidgets(
    'debounces typing and keeps a paginated list through keyboard dismissal and details',
    (tester) async {
      tester.view.physicalSize = const Size(320, 650);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final search = _PageSearchGateway();
      final controller = RestaurantSearchController(
        searchGateway: search,
        lookupGateway: const _PageLookupGateway(),
      );
      addTearDown(controller.dispose);
      await controller.loadViewport(_viewport);
      await tester.pumpWidget(_TestApp(controller: controller));
      await tester.pumpAndSettle();

      final input = find.byKey(const ValueKey('home-search-input'));
      await tester.tap(input);
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('discovery-thuraya-star')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('thuraya-bottom-navigation')),
        findsNothing,
      );
      await tester.enterText(input, 'ma');
      await tester.pump(const Duration(milliseconds: 160));
      await tester.enterText(input, 'many');
      await tester.pump(const Duration(milliseconds: 280));
      expect(search.pageCursors, isEmpty);
      await tester.pumpAndSettle();
      expect(search.pageCursors, [null]);
      expect(find.text(r'$'), findsNothing);

      final list = find.byKey(const PageStorageKey('restaurant-results-list'));
      await tester.drag(list, const Offset(0, -400));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(controller.isDiscovering, isTrue);
      expect(tester.widget<TextField>(input).controller!.text, 'many');

      final last = find.byKey(const ValueKey('restaurant-result-114'));
      final scrollable = find.descendant(
        of: list,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(last, 240, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(search.pageCursors, [null, 107]);
      expect(controller.results, hasLength(16));
      final offset = tester.state<ScrollableState>(scrollable).position.pixels;
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(find.text('details-114'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(controller.isDiscovering, isTrue);
      expect(controller.filters.searchText, 'many');
      expect(controller.results, hasLength(16));
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        closeTo(offset, 1),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('only searches the map bounds after an explicit area action', (
    tester,
  ) async {
    final search = _PageSearchGateway();
    final controller = RestaurantSearchController(
      searchGateway: search,
      lookupGateway: const _PageLookupGateway(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    await tester.pumpWidget(_TestApp(controller: controller));
    await tester.pumpAndSettle();

    final input = find.byKey(const ValueKey('home-search-input'));
    await tester.enterText(input, 'burger');
    await tester.tap(find.byKey(const ValueKey('home-search-submit')));
    await tester.pumpAndSettle();
    expect(
      search.requestedBounds.last,
      same(SupportedMapRegions.riyadh.bounds),
    );

    await tester.tap(find.byKey(const ValueKey('results-map-view')));
    await tester.pumpAndSettle();
    final before = search.requests.length;
    final moved = _viewport.expandedBy(.25);
    await controller.loadViewport(moved);
    await tester.pumpAndSettle();
    expect(search.requests.length, before);

    await tester.tap(find.byKey(const ValueKey('search-this-area')));
    await tester.pumpAndSettle();
    expect(controller.isAreaSearch, isTrue);
    expect(search.requestedBounds.last, same(moved));
    expect(controller.filters.searchText, 'burger');
    expect(find.byKey(const ValueKey('search-this-area')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('search-city-scope')));
    await tester.pumpAndSettle();
    expect(controller.isAreaSearch, isFalse);
    expect(
      search.requestedBounds.last,
      same(SupportedMapRegions.riyadh.bounds),
    );
  });

  testWidgets(
    'compact filter sheet keeps the award and editorial filters independent',
    (tester) async {
      tester.view.physicalSize = const Size(320, 650);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final controller = RestaurantSearchController(
        searchGateway: _PageSearchGateway(),
        lookupGateway: const _PageLookupGateway(),
      );
      addTearDown(controller.dispose);
      await controller.loadViewport(_viewport);
      await tester.pumpWidget(_TestApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('home-search-input')),
        'mixed',
      );
      await tester.tap(find.byKey(const ValueKey('home-filter')));
      await tester.pumpAndSettle();
      final apply = find.byKey(const ValueKey('filter-show-results'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(apply).dy, lessThanOrEqualTo(420));
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final award = find.byKey(const ValueKey('filter-thuraya-star'));
      final filterScroll = find.byKey(
        const ValueKey('restaurant-filter-scroll'),
      );
      for (
        var attempt = 0;
        attempt < 6 && award.hitTestable().evaluate().isEmpty;
        attempt++
      ) {
        await tester.drag(filterScroll, const Offset(0, -230));
        await tester.pumpAndSettle();
      }
      expect(award.hitTestable(), findsOneWidget);
      await tester.tap(award);
      await tester.tap(apply);
      await tester.pumpAndSettle();

      expect(controller.filters.hasThurayaStar, isTrue);
      expect(controller.filters.hasThurayaRating, isFalse);
      expect(controller.results.map((venue) => venue.id), [10]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'explicit close exits and submitted queries can be reused or removed',
    (tester) async {
      final controller = RestaurantSearchController(
        searchGateway: _PageSearchGateway(),
        lookupGateway: const _PageLookupGateway(),
      );
      addTearDown(controller.dispose);
      await controller.loadViewport(_viewport);
      await tester.pumpWidget(_TestApp(controller: controller));
      await tester.pumpAndSettle();

      final input = find.byKey(const ValueKey('home-search-input'));
      await tester.enterText(input, 'burger');
      await tester.tap(find.byKey(const ValueKey('home-search-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('home-search-clear')));
      await tester.pumpAndSettle();
      expect(controller.isDiscovering, isTrue);
      final recent = find.byKey(const ValueKey(('discovery-recent', 'burger')));
      expect(recent, findsOneWidget);
      await tester.tap(
        find.descendant(of: recent, matching: find.text('burger')),
      );
      await tester.pumpAndSettle();
      expect(controller.filters.searchText, 'burger');
      await tester.tap(find.byKey(const ValueKey('home-search-clear')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: recent, matching: find.byType(IconButton)),
      );
      await tester.pumpAndSettle();
      expect(recent, findsNothing);
      await tester.tap(find.byKey(const ValueKey('home-search-close')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(input).controller!.text, isEmpty);
      expect(controller.isDiscovering, isFalse);
      expect(
        find.byKey(const ValueKey('thuraya-bottom-navigation')),
        findsOneWidget,
      );
    },
  );
}

class _TestApp extends StatelessWidget {
  _TestApp({required this.controller});

  final RestaurantSearchController controller;
  final RestaurantDetailsService restaurantDetailsService =
      _SearchPreviewDetailsService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomePage(
        controller: controller,
        restaurantDetailsService: restaurantDetailsService,
      ),
      onGenerateRoute: (settings) {
        if (Uri.tryParse(settings.name ?? '')?.path ==
            AppRouteNames.restaurantDetails) {
          return MaterialPageRoute<void>(
            builder: (_) =>
                Scaffold(body: Text('details-${settings.arguments}')),
          );
        }
        return null;
      },
    );
  }
}

class _SearchPreviewDetailsService extends RestaurantDetailsService {
  @override
  Future<RestaurantDetailsDto> getDetails(
    int restaurantId, {
    int? branchId,
  }) async {
    return RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'id': restaurantId,
    });
  }
}

class _PageSearchGateway
    implements RestaurantSearchGateway, RestaurantPagedSearchGateway {
  final List<RestaurantSearchFilters> requests = [];
  final List<SupportedMapBounds> requestedBounds = [];
  final List<int?> pageCursors = [];
  bool failNextPage = false;

  @override
  Future<List<RestaurantMapMarker>> loadViewport(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    required SupportedMapBounds cacheExtent,
    required bool includeListMetadata,
  }) async {
    requests.add(filters);
    requestedBounds.add(bounds);
    return switch (filters.searchText) {
      '__empty__' => const [],
      'mixed' => const [_restaurant, _thurayaRestaurant],
      'ثريا' || 'ثريا الرياض' => const [_thurayaRestaurant],
      _ => const [_restaurant],
    };
  }

  @override
  Future<RestaurantSearchPage> loadSearchPage(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    int? afterId,
  }) async {
    pageCursors.add(afterId);
    if (failNextPage) {
      failNextPage = false;
      throw StateError('Offline');
    }
    final base = await loadViewport(
      filters,
      bounds,
      cacheExtent: bounds,
      includeListMetadata: true,
    );
    if (filters.searchText != 'many') {
      return RestaurantSearchPage(items: base, nextAfterId: null);
    }
    final start = afterId == null ? 100 : afterId + 1;
    return RestaurantSearchPage(
      items: List.generate(
        8,
        (index) => RestaurantMapMarker(
          id: start + index,
          name: 'Restaurant ${start + index}',
          nameArabic: 'مطعم ${start + index}',
          latitude: 24.71,
          longitude: 46.67,
          hasThurayaStar: false,
        ),
      ),
      nextAfterId: afterId == null ? 107 : null,
    );
  }
}

const _viewport = SupportedMapBounds(
  southwestLatitude: 24.6,
  southwestLongitude: 46.5,
  northeastLatitude: 24.8,
  northeastLongitude: 46.8,
);

class _PageLookupGateway implements RestaurantLookupGateway {
  const _PageLookupGateway();

  @override
  Future<List<RestaurantLookupItemDto>> getCategories() async => const [
    RestaurantLookupItemDto(id: 6, name: 'Italian', description: null),
    RestaurantLookupItemDto(id: 8, name: 'Japanese', description: null),
  ];

  @override
  Future<List<NeighborhoodLookupDto>> getNeighborhoods() async => const [];

  @override
  Future<List<RestaurantLookupItemDto>> getPriceLevels() async => const [
    RestaurantLookupItemDto(id: 1, name: 'Cheap', description: null),
    RestaurantLookupItemDto(id: 2, name: 'Medium', description: null),
    RestaurantLookupItemDto(id: 3, name: 'Expensive', description: null),
    RestaurantLookupItemDto(id: 4, name: 'Very Expensive', description: null),
  ];
}

const _restaurant = RestaurantMapMarker(
  id: 9,
  name: 'Burger House',
  nameArabic: 'بيت البرجر',
  latitude: 24.71,
  longitude: 46.67,
  priceLevelId: 2,
  priceLevelName: 'Medium',
  hasThurayaStar: false,
  adminRatingAverage: 4,
  adminRatingCount: 1,
  thurayaRatingAverage: 8,
  thurayaReviewCount: 1,
  thurayaCategoryRatings: ThurayaCategoryRatingsDto(
    taste: 4.2,
    foodQualityForPrice: 3,
    atmosphere: 4,
    service: 4,
  ),
  userRatingAverage: 4.5,
  reviewCount: 12,
  mainPhotoUrl: null,
  primaryCategoryId: 6,
  primaryCategoryName: 'Italian',
  neighborhoodId: 4,
  neighborhoodNameAr: 'العليا',
  neighborhoodNameEn: 'Al Olaya',
  address: 'العليا، الرياض',
);

const _thurayaRestaurant = RestaurantMapMarker(
  id: 10,
  name: 'Thuraya Riyadh',
  nameArabic: 'ثريا الرياض',
  latitude: 24.72,
  longitude: 46.68,
  hasThurayaStar: true,
  neighborhoodNameAr: 'العليا',
  neighborhoodNameEn: 'Al Olaya',
);
