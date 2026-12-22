import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/discovery_content.dart';
import 'package:thuraya/features/home/presentation/widgets/home_controls.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_filter_sheet.dart';
import 'package:thuraya/features/home/presentation/widgets/thuraya_map.dart';
import 'package:thuraya/features/home/services/current_location_service.dart';
import 'package:thuraya/features/home/services/recent_restaurant_searches.dart';
import 'package:thuraya/features/home/services/restaurant_map_session_cache.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.controller,
    this.restaurantDetailsService,
    this.recentSearches = const RecentRestaurantSearches(),
  });

  final RestaurantSearchController? controller;
  final RestaurantDetailsService? restaurantDetailsService;
  final RecentRestaurantSearches recentSearches;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const _searchDelay = Duration(milliseconds: 300);

  late final RestaurantSearchController _controller;
  late final TextEditingController _searchInput;
  final _resultsScroll = ScrollController();
  List<String> _history = const [];
  Future<void> _saveHistory = Future<void>.value();
  int _historyRevision = 0;
  Timer? _debounce;
  CurrentCoordinates? _origin;
  RestaurantMapMarker? _selectedRestaurant;
  bool _openingDetails = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? RestaurantSearchController();
    _searchInput = TextEditingController(text: _controller.filters.searchText);
    WidgetsBinding.instance.addObserver(this);
    RestaurantMapSessionCache.revision.addListener(_refreshLocations);
    _resultsScroll.addListener(_loadMoreNearEnd);
    unawaited(_controller.initialize());
    unawaited(_restoreHistory());
  }

  void _refreshLocations() {
    if (mounted) _controller.refreshAfterReview();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _controller.resultsAreStale) {
      _refreshLocations();
    }
  }

  Future<void> _restoreHistory() async {
    try {
      final queries = await widget.recentSearches.load();
      if (mounted && _historyRevision == 0) {
        setState(() => _history = queries);
      }
    } catch (_) {
      // Storage availability does not affect search.
    }
  }

  void _updateHistory(List<String> queries) {
    _historyRevision++;
    setState(() => _history = queries);
    _saveHistory = _saveHistory.then((_) async {
      try {
        await widget.recentSearches.save(queries);
      } catch (_) {
        // The history remains available for the current session.
      }
    });
  }

  void _rememberQuery() {
    final query = _searchInput.text.trim();
    if (query.isEmpty || (_history.isNotEmpty && _history.first == query)) {
      return;
    }
    _updateHistory(
      [
        query,
        for (final recent in _history)
          if (recent.toLowerCase() != query.toLowerCase()) recent,
      ].take(RecentRestaurantSearches.maximumEntries).toList(),
    );
  }

  void _loadMoreNearEnd() {
    if (_controller.resultsView != RestaurantResultsView.list ||
        _controller.hasMoreError ||
        !_resultsScroll.hasClients ||
        _resultsScroll.position.extentAfter > 320) {
      return;
    }
    unawaited(_controller.loadMore());
  }

  void _scrollToStart() {
    if (_resultsScroll.hasClients && _resultsScroll.offset != 0) {
      _resultsScroll.jumpTo(0);
    }
  }

  void _openSearch() {
    if (_controller.isDiscovering) return;
    _controller.beginDiscovery();
    _scrollToStart();
  }

  void _changeQuery(String value) {
    _openSearch();
    _debounce?.cancel();
    final next = _controller.filters.copyWith(searchText: value.trim());
    final changed = next.cacheSignature != _controller.filters.cacheSignature;
    unawaited(_controller.applyFilters(next, deferSearch: true));
    if (!changed) {
      if (_controller.isLoading && _controller.hasDiscoveryCriteria) {
        _debounce = Timer(
          _searchDelay,
          () => unawaited(_controller.search(force: true)),
        );
      }
      return;
    }
    _clearSelection();
    _scrollToStart();
    if (!_controller.hasDiscoveryCriteria) return;
    _debounce = Timer(
      _searchDelay,
      () => unawaited(_controller.search(force: true)),
    );
  }

  Future<void> _submitSearch() async {
    _openSearch();
    _debounce?.cancel();
    _rememberQuery();
    FocusScope.of(context).unfocus();
    if (!_controller.hasCurrentResults ||
        _controller.hasSearchError ||
        _controller.isLoading) {
      await _controller.search(force: true);
    }
  }

  Future<void> _reuseQuery(String query) async {
    _searchInput.text = query;
    _changeQuery(query);
    await _submitSearch();
  }

  void _clearQuery() {
    _searchInput.clear();
    _changeQuery('');
  }

  Future<void> _closeSearch() async {
    _debounce?.cancel();
    _searchInput.clear();
    FocusScope.of(context).unfocus();
    _clearSelection();
    await _controller.endDiscovery();
    _scrollToStart();
  }

  void _clearSelection() {
    if (_selectedRestaurant != null) {
      setState(() => _selectedRestaurant = null);
    }
  }

  Future<void> _openFilters() async {
    // A draft is committed only when the shared sheet returns it.
    FocusScope.of(context).unfocus();
    final filters = await showModalBottomSheet<RestaurantSearchFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: ThurayaMotion.reduce(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: ThurayaMotion.surface,
              reverseDuration: ThurayaMotion.selection,
            ),
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x5926201D),
      builder: (context) => RestaurantFilterSheet(
        controller: _controller,
        initialFilters: _controller.filters,
      ),
    );
    if (filters == null || !mounted) return;
    await _applyFilters(filters);
  }

  Future<void> _applyFilters(RestaurantSearchFilters filters) async {
    _debounce?.cancel();
    _clearSelection();
    if (_searchInput.text != filters.searchText) {
      _searchInput.text = filters.searchText;
    }
    final pending = _controller.isLoading && !_controller.hasCurrentResults;
    final changed =
        filters.cacheSignature != _controller.filters.cacheSignature;
    final request = _controller.applyFilters(filters);
    if (changed) _scrollToStart();
    await request;
    if (pending && !changed) await _controller.search(force: true);
  }

  Future<void> _clearFilters() => _applyFilters(
    RestaurantSearchFilters(searchText: _controller.filters.searchText),
  );

  Future<void> _searchThisArea() async {
    _debounce?.cancel();
    _clearSelection();
    FocusScope.of(context).unfocus();
    final work = _controller.searchThisArea();
    _scrollToStart();
    await work;
  }

  Future<void> _searchCity() async {
    _debounce?.cancel();
    _clearSelection();
    final work = _controller.searchCity();
    _scrollToStart();
    await work;
  }

  void _changeView(RestaurantResultsView view) {
    FocusScope.of(context).unfocus();
    _controller.setResultsView(view);
  }

  Future<void> _openVenue(RestaurantMapMarker venue) async {
    if (_openingDetails) return;
    _openingDetails = true;
    FocusScope.of(context).unfocus();
    if (_controller.isDiscovering) _rememberQuery();
    try {
      await Navigator.of(context).pushNamed(
        AppRouteNames.restaurantDetailsFor(
          venue.id,
          branchId: venue.branch?.id,
        ),
        arguments: venue.branch == null
            ? venue.id
            : RestaurantTarget(venue.id, venue.branch!.id, origin: _origin),
      );
    } finally {
      _openingDetails = false;
    }
  }

  void _onMapSelectionChanged(RestaurantMapMarker? venue) {
    if (_selectedRestaurant?.markerId == venue?.markerId) return;
    setState(() => _selectedRestaurant = venue);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    RestaurantMapSessionCache.revision.removeListener(_refreshLocations);
    _resultsScroll.dispose();
    _searchInput.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  double? _headerHeight;

  void _onHeaderSize(Size size) {
    if (!mounted || size.height == _headerHeight) return;
    setState(() => _headerHeight = size.height);
  }

  Widget _header(
    BuildContext context,
    bool discovery,
    bool keyboard,
    bool floating,
    String regionName,
  ) => SafeArea(
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 690),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xs),
              HomeSearchBar(
                controller: _searchInput,
                onSearch: _submitSearch,
                onChanged: _changeQuery,
                onFocusChanged: (focused) {
                  if (focused) _openSearch();
                },
                onOpen: _openSearch,
                onClose: _closeSearch,
                onClear: _clearQuery,
                isSearchOpen: discovery,
                activeFilterCount: _controller.filters.activeFilterCount,
                onFilters: _openFilters,
              ),
              if (!keyboard || discovery) ...[
                // The count and inline switch only matter while searching;
                // browsing uses the floating Map/List button instead.
                if (discovery)
                  HomeResultsToolbar(
                    count: _controller.results.length,
                    showCount: _controller.hasCurrentResults,
                    partialCount: _controller.hasMore,
                    listSelected:
                        _controller.resultsView == RestaurantResultsView.list,
                    onViewChanged: _changeView,
                  ),
                if (discovery && _controller.hasDiscoveryCriteria && !keyboard)
                  DiscoveryScope(
                    isArea: _controller.isAreaSearch,
                    regionName: regionName,
                    onCity: _searchCity,
                  ),
                if (_controller.filters.hasFilters ||
                    (!discovery && _controller.filters.hasSearchText))
                  HomeActiveFilters(
                    controller: _controller,
                    onApply: _applyFilters,
                    onClearAll: discovery
                        ? _clearFilters
                        : () => _applyFilters(RestaurantSearchFilters()),
                    showQuery: !discovery,
                  ),
              ],
              if (!discovery) const SizedBox(height: AppSpacing.xs),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
      final discovery = _controller.isDiscovering;
      final list = _controller.resultsView == RestaurantResultsView.list;
      final l10n = AppLocalizations.of(context);
      final regionName = _controller.region.localizedName(
        Localizations.localeOf(context).languageCode,
      );
      // The map runs edge to edge under a floating search bar while browsing.
      final floating = !list && !discovery && !keyboard;
      final topInset = MediaQuery.paddingOf(context).top;
      final headerHeight = _headerHeight ?? topInset + 64;
      return PopScope(
        canPop: !discovery && _selectedRestaurant == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_selectedRestaurant != null) {
            _clearSelection();
          } else if (discovery) {
            unawaited(_closeSearch());
          }
        },
        child: Scaffold(
          extendBody: true,
          backgroundColor: context.colors.background,
          bottomNavigationBar: keyboard || discovery
              ? null
              : const ThurayaBottomNavigationBar(
                  selectedTab: ThurayaNavigationTab.home,
                ),
          body: SafeArea(
            top: false,
            bottom: keyboard || discovery,
            child: Builder(
              builder: (bodyContext) => Stack(
                key: const ValueKey('home-page'),
                children: [
                  Positioned.fill(
                    child: MediaQuery.removePadding(
                      context: bodyContext,
                      removeTop: true,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: floating ? 0 : headerHeight,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            IndexedStack(
                              index: _controller.resultsView.index,
                              children: [
                                HeroMode(
                                  enabled: !list,
                                  child: Builder(
                                    builder: (bodyContext) => ThurayaMap(
                                      onLocation: (position) =>
                                          setState(() => _origin = position),
                                      region: _controller.region,
                                      restaurants: _controller.results,
                                      selectedRestaurant: _selectedRestaurant,
                                      onSelectedRestaurantChanged:
                                          _onMapSelectionChanged,
                                      restaurantDetailsService:
                                          widget.restaurantDetailsService,
                                      onViewportChanged:
                                          _controller.loadViewport,
                                      fitRestaurants:
                                          _controller.shouldFitSearchResults,
                                      fitRequestId:
                                          _controller.cameraFitRequestId,
                                      showOverlays: !keyboard,
                                      padding: EdgeInsets.only(
                                        // Pins and camera fits stay clear of the
                                        // floating header.
                                        top: floating ? headerHeight : 0,
                                        bottom: MediaQuery.paddingOf(
                                          bodyContext,
                                        ).bottom,
                                      ),
                                    ),
                                  ),
                                ),
                                HeroMode(
                                  enabled: list,
                                  child:
                                      discovery &&
                                          !_controller.hasDiscoveryCriteria
                                      ? DiscoveryLanding(
                                          controller: _controller,
                                          recent: _history,
                                          onRecent: _reuseQuery,
                                          onRemoveRecent: (query) =>
                                              _updateHistory(
                                                _history
                                                    .where(
                                                      (item) => item != query,
                                                    )
                                                    .toList(),
                                              ),
                                          onClearRecent: () =>
                                              _updateHistory(const []),
                                          onApply: _applyFilters,
                                          onArea: _searchThisArea,
                                        )
                                      : DiscoveryResults(
                                          origin: _origin,
                                          controller: _controller,
                                          scrollController: _resultsScroll,
                                          onVenue: _openVenue,
                                          onClearFilters: _clearFilters,
                                          onCity: _searchCity,
                                          onClearQuery: _clearQuery,
                                        ),
                                ),
                              ],
                            ),
                            if (!list && discovery && !keyboard)
                              DiscoveryMapActions(
                                controller: _controller,
                                onArea: _searchThisArea,
                              ),
                            if (!list && _controller.isLoading)
                              PositionedDirectional(
                                top: floating ? topInset : 0,
                                start: 0,
                                end: 0,
                                child: LinearProgressIndicator(
                                  key: const ValueKey(
                                    'restaurant-search-loading',
                                  ),
                                  minHeight: 2,
                                  color: context.colors.primary,
                                  backgroundColor: Colors.transparent,
                                ),
                              ),
                            if (!list &&
                                !keyboard &&
                                _selectedRestaurant == null &&
                                (!discovery ||
                                    _controller.hasDiscoveryCriteria))
                              HomeResultsFeedback(
                                controller: _controller,
                                // Below the floating header, or below the
                                // "Search this area" / "More pins" row when
                                // it shows.
                                top: floating
                                    ? headerHeight + AppSpacing.sm
                                    : discovery &&
                                          (_controller.canSearchThisArea ||
                                              _controller.hasMore)
                                    ? 52 + HomeDesign.target + AppSpacing.md
                                    : AppSpacing.sm,
                                clearLabel: discovery
                                    ? _controller.isAreaSearch
                                          ? l10n.discoveryBroadenArea
                                          : _controller.filters.hasFilters
                                          ? l10n.discoveryResetFilters
                                          : l10n.discoveryClearQuery
                                    : null,
                                onClear: discovery
                                    ? _controller.isAreaSearch
                                          ? _searchCity
                                          : _controller.filters.hasFilters
                                          ? _clearFilters
                                          : _clearQuery
                                    : () => _applyFilters(
                                        RestaurantSearchFilters(),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!discovery &&
                      !keyboard &&
                      (list || _selectedRestaurant == null))
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom:
                          MediaQuery.paddingOf(bodyContext).bottom +
                          HomeDesign.mapControlsInset,
                      child: Center(
                        child: HomeViewToggleButton(
                          listSelected: list,
                          onViewChanged: _changeView,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _SizeReporter(
                      onSize: _onHeaderSize,
                      // Over the map the header is only the floating search
                      // bar; over lists and search it sits on the page color.
                      child: floating
                          ? _header(
                              context,
                              discovery,
                              keyboard,
                              floating,
                              regionName,
                            )
                          : ColoredBox(
                              color: context.colors.background,
                              child: _header(
                                context,
                                discovery,
                                keyboard,
                                floating,
                                regionName,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Reports its child's laid-out size after the frame, so the page can keep
/// the map and lists clear of the floating header.
class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) => renderObject.onSize = onSize;
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onSize);

  ValueChanged<Size> onSize;
  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reported) return;
    final reported = _reported = size;
    SchedulerBinding.instance.addPostFrameCallback((_) => onSize(reported));
  }
}
