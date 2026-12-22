import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/presentation/restaurant_map_camera.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_map_preview.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_map_preview_card.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_layer.dart';
import 'package:thuraya/features/home/services/current_location_service.dart';
import 'package:thuraya/features/home/services/restaurant_map_service.dart';
import 'package:thuraya/features/home/services/thuraya_map_style_loader.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ThurayaMap extends StatefulWidget {
  const ThurayaMap({
    super.key,
    this.region = SupportedMapRegions.riyadh,
    this.padding = EdgeInsets.zero,
    this.onMapCreated,
    this.onLocation,
    this.locationService = const CurrentLocationService(),
    this.restaurantMapService,
    this.restaurantDetailsService,
    this.restaurants,
    this.selectedRestaurant,
    this.onSelectedRestaurantChanged,
    this.onViewportChanged,
    this.fitRestaurants = false,
    this.fitRequestId = 0,
    this.showOverlays = true,
  });

  static const String customStyleAsset = 'assets/map/thuraya_map_style.json';

  final SupportedMapRegion region;
  final EdgeInsets padding;
  final MapCreatedCallback? onMapCreated;
  final ValueChanged<CurrentCoordinates>? onLocation;
  final CurrentLocationService locationService;
  final RestaurantMapService? restaurantMapService;
  final RestaurantDetailsService? restaurantDetailsService;
  final List<RestaurantMapMarker>? restaurants;
  final RestaurantMapMarker? selectedRestaurant;
  final ValueChanged<RestaurantMapMarker?>? onSelectedRestaurantChanged;
  final Future<void> Function(SupportedMapBounds bounds)? onViewportChanged;
  final bool fitRestaurants;
  final bool showOverlays;

  /// Identifies a new search fit; marker refreshes must retain the same value.
  final int fitRequestId;

  @override
  State<ThurayaMap> createState() => _ThurayaMapState();
}

class _ThurayaMapState extends State<ThurayaMap>
    with SingleTickerProviderStateMixin {
  // The preview sheet sits just above the dock, clear of the (i) credits
  // button underneath it. The location and Map/List buttons hide meanwhile.
  static const double _previewSheetInset = HomeDesign.mapControlsInset + 8;
  static const Duration _markerRequestDebounce = Duration(milliseconds: 350);

  MapLibreMapController? _mapController;
  late final RestaurantMapService _restaurantMapService;
  late final bool _ownsRestaurantMapService;
  Timer? _markerDebounce;
  Timer? _attributionNoticeTimer;
  Map<int, RestaurantMapMarker> _visibleRestaurantMarkers = const {};
  CurrentCoordinates? _origin;
  RestaurantMapMarker? _selectedRestaurant;
  late double _currentZoom;
  int _markerRequestGeneration = 0;
  int _cameraIntent = 0;
  int? _pendingFitIntent = 0;
  int _sourceRevision = 0;
  int _selectionRevision = 0;
  Future<void> _layerWrites = Future.value();
  bool _isPlacePickerOpen = false;
  bool _needsSelectionFocus = false;
  bool _isStyleLoaded = false;
  bool _isMarkerLayerReady = false;
  bool _hasShownMarkerError = false;
  bool _isOpeningRestaurantDetails = false;
  bool _isLocating = false;
  bool _showAttributionNotice = true;
  late Future<String> _mapStyle;
  (String, bool)? _styleKey;
  Size? _mapViewportSize;
  double? _previewHeight;
  int? _selectionIntent;
  late final AnimationController _selectionAnimation;
  double _markerImagePixelRatio = 1;
  double? _pendingSelectionScale;
  bool _isWritingSelectionScale = false;

  @override
  void initState() {
    super.initState();
    _selectionAnimation = AnimationController(
      vsync: this,
      duration: RestaurantMarkerLayer.selectionDuration,
      value: 1,
    )..addListener(_onSelectionAnimationTick);
    _currentZoom = widget.region.initialZoom;
    _ownsRestaurantMapService = widget.restaurantMapService == null;
    _restaurantMapService =
        widget.restaurantMapService ?? RestaurantMapService();
    _selectedRestaurant = widget.selectedRestaurant;
    _needsSelectionFocus = _selectedRestaurant != null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_styleKey == (language, dark)) return;
    _styleKey = (language, dark);
    _mapStyle = ThurayaMapStyleLoader.loadForCurrentPlatform(
      styleAsset: ThurayaMap.customStyleAsset,
      languageCode: language,
      dark: dark,
    );
  }

  @override
  void didUpdateWidget(covariant ThurayaMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fitRequestId != widget.fitRequestId) {
      _pendingFitIntent = ++_cameraIntent;
    }
    // A parent echoing a native marker selection must not focus it twice.
    if (oldWidget.selectedRestaurant?.markerId !=
            widget.selectedRestaurant?.markerId &&
        _selectedRestaurant?.markerId != widget.selectedRestaurant?.markerId) {
      _setSelection(widget.selectedRestaurant);
    }
    final fitIntent = _takeFitIntent();
    if ((!identical(oldWidget.restaurants, widget.restaurants) ||
            fitIntent != null) &&
        widget.restaurants != null &&
        _isStyleLoaded &&
        _isMarkerLayerReady &&
        _mapController != null) {
      final requestGeneration = ++_markerRequestGeneration;
      unawaited(
        _showControlledRestaurants(
          controller: _mapController!,
          markers: widget.restaurants!,
          requestGeneration: requestGeneration,
          fitCameraIntent: fitIntent,
        ),
      );
    }
  }

  int? _takeFitIntent() {
    if (!widget.fitRestaurants || !_isMarkerLayerReady) return null;
    final intent = _pendingFitIntent;
    _pendingFitIntent = null;
    return _selectedRestaurant == null ? intent : null;
  }

  bool _isCurrentCameraIntent(int intent) => mounted && intent == _cameraIntent;

  // All programmatic movement passes through this gate. Async work captures an
  // intent before waiting, so a later selection or user gesture always wins.
  Future<void> _updateCamera(
    CameraUpdate update,
    int intent, {
    bool animate = true,
  }) async {
    final controller = _mapController;
    if (controller == null || !_isCurrentCameraIntent(intent)) return;
    if (animate && !ThurayaMotion.reduce(context)) {
      await controller.animateCamera(
        update,
        duration: const Duration(milliseconds: 400),
      );
    } else {
      await controller.moveCamera(update);
    }
  }

  void _onMapPointerDown(PointerDownEvent _) {
    _cameraIntent++;
    _needsSelectionFocus = false;
  }

  Future<void> _writeLayers(Future<void> Function() write) {
    final next = _layerWrites.then((_) async {
      if (mounted) await write();
    });
    // Recover the queue after a transient native/style error without swallowing
    // the error returned to the caller of this particular operation.
    _layerWrites = next.catchError((Object error, StackTrace stack) {
      debugPrint('Unable to update restaurant map layers: $error');
    });
    return next;
  }

  void _onMapCreated(MapLibreMapController controller) {
    _mapController?.onFeatureTapped.remove(_onRestaurantMarkerTapped);
    _mapController = controller;
    controller.onFeatureTapped.add(_onRestaurantMarkerTapped);
    widget.onMapCreated?.call(controller);
    setState(() {});
  }

  void _onStyleLoaded() {
    final controller = _mapController;
    if (controller == null) {
      return;
    }
    _isStyleLoaded = true;
    _isMarkerLayerReady = false;
    _selectionAnimation.stop();
    _pendingSelectionScale = null;
    if (!kIsWeb && _showAttributionNotice) {
      _attributionNoticeTimer?.cancel();
      // OSM permits collapsing visible credits after five seconds. The native
      // information button keeps the source and licence links available.
      // https://osmfoundation.org/wiki/Attribution_Guidelines#Interactive_maps
      _attributionNoticeTimer = Timer(
        const Duration(seconds: 5),
        _dismissAttributionNotice,
      );
    }
    setState(() {
      _visibleRestaurantMarkers = const {};
    });
    unawaited(_initializeRestaurantMarkerLayer(controller));
  }

  Future<void> _initializeRestaurantMarkerLayer(
    MapLibreMapController controller,
  ) async {
    try {
      // Native addImage uses screen density; Web registers sprites at 1x.
      _markerImagePixelRatio = kIsWeb
          ? 1.0
          : MediaQuery.devicePixelRatioOf(context);
      await RestaurantMarkerLayer.install(
        controller,
        imagePixelRatio: _markerImagePixelRatio,
        colors: context.colors,
      );
      if (!mounted || _mapController != controller || !_isStyleLoaded) {
        return;
      }
      _isMarkerLayerReady = true;
      final controlledRestaurants = widget.restaurants;
      if (controlledRestaurants == null) {
        _scheduleMarkerRefresh(immediate: true);
      } else {
        final requestGeneration = ++_markerRequestGeneration;
        await _showControlledRestaurants(
          controller: controller,
          markers: controlledRestaurants,
          requestGeneration: requestGeneration,
          fitCameraIntent: _takeFitIntent(),
        );
        if (widget.onViewportChanged != null) {
          _scheduleMarkerRefresh(immediate: true);
        }
      }
      final selected = _selectedRestaurant;
      if (selected != null && _needsSelectionFocus) {
        _setSelection(selected);
      }
    } catch (error, stackTrace) {
      debugPrint('Unable to install restaurant marker layers: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted && _mapController == controller) {
        _showMapMessage(
          AppLocalizations.of(context).restaurantMarkersUnavailable,
          icon: Icons.cloud_off_outlined,
        );
      }
    }
  }

  void _onCameraMove(CameraPosition position) {
    _currentZoom = position.zoom;
    if (widget.restaurants != null && widget.onViewportChanged == null) return;
    _markerDebounce?.cancel();
    _markerRequestGeneration++;
  }

  void _onCameraIdle() {
    if (widget.restaurants == null || widget.onViewportChanged != null) {
      _scheduleMarkerRefresh();
    }
  }

  void _scheduleMarkerRefresh({bool immediate = false}) {
    if (!_isStyleLoaded || !_isMarkerLayerReady || _mapController == null) {
      return;
    }

    _markerDebounce?.cancel();
    final requestGeneration = ++_markerRequestGeneration;
    if (immediate) {
      unawaited(_loadRestaurantMarkers(requestGeneration));
      return;
    }

    _markerDebounce = Timer(
      _markerRequestDebounce,
      () => _loadRestaurantMarkers(requestGeneration),
    );
  }

  Future<void> _loadRestaurantMarkers(int requestGeneration) async {
    final controller = _mapController;
    if (controller == null || requestGeneration != _markerRequestGeneration) {
      return;
    }

    try {
      final visibleRegion = await controller.getVisibleRegion();
      if (!mounted || requestGeneration != _markerRequestGeneration) {
        return;
      }

      final visibleBounds = SupportedMapBounds(
        southwestLatitude: visibleRegion.southwest.latitude,
        southwestLongitude: visibleRegion.southwest.longitude,
        northeastLatitude: visibleRegion.northeast.latitude,
        northeastLongitude: visibleRegion.northeast.longitude,
      );
      final supportedViewport = widget.region.bounds.intersection(
        visibleBounds,
      );
      if (supportedViewport == null) {
        return;
      }

      final onViewportChanged = widget.onViewportChanged;
      if (onViewportChanged != null) {
        await onViewportChanged(supportedViewport);
        return;
      }

      final markers = await _restaurantMapService.loadViewport(
        RestaurantSearchFilters(),
        supportedViewport,
        cacheExtent: widget.region.bounds,
        includeListMetadata: false,
      );
      if (!mounted || requestGeneration != _markerRequestGeneration) {
        return;
      }

      await _replaceRestaurantMarkers(
        controller: controller,
        markers: markers,
        requestGeneration: requestGeneration,
      );
      if (requestGeneration == _markerRequestGeneration) {
        _hasShownMarkerError = false;
      }
    } catch (_) {
      if (!mounted ||
          requestGeneration != _markerRequestGeneration ||
          _hasShownMarkerError) {
        return;
      }
      _hasShownMarkerError = true;
      _showMapMessage(
        AppLocalizations.of(context).restaurantMarkersUnavailable,
        icon: Icons.cloud_off_outlined,
      );
    }
  }

  Future<void> _replaceRestaurantMarkers({
    required MapLibreMapController controller,
    required List<RestaurantMapMarker> markers,
    required int requestGeneration,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    await _writeLayers(() async {
      if (_mapController != controller ||
          requestGeneration != _markerRequestGeneration) {
        return;
      }
      await RestaurantMarkerLayer.update(controller, markers, languageCode);
      if (!mounted || _mapController != controller) return;
      final markersById = {
        for (final marker in markers) marker.markerId: marker,
      };
      _sourceRevision++;
      setState(() {
        _visibleRestaurantMarkers = markersById;
        // A viewport refresh may omit the selected place. Its separate source
        // must keep the highlight and preview until the user dismisses it.
        _selectedRestaurant =
            markersById[_selectedRestaurant?.markerId] ?? _selectedRestaurant;
      });
      await RestaurantMarkerLayer.updateSelected(
        controller,
        _selectedRestaurant,
        languageCode,
      );
    });
  }

  Future<void> _showControlledRestaurants({
    required MapLibreMapController controller,
    required List<RestaurantMapMarker> markers,
    required int requestGeneration,
    required int? fitCameraIntent,
  }) async {
    await _replaceRestaurantMarkers(
      controller: controller,
      markers: markers,
      requestGeneration: requestGeneration,
    );
    if (fitCameraIntent == null ||
        !_isCurrentCameraIntent(fitCameraIntent) ||
        _selectedRestaurant != null ||
        markers.isEmpty ||
        !mounted ||
        requestGeneration != _markerRequestGeneration) {
      return;
    }

    if (markers.length == 1) {
      final restaurant = markers.single;
      await _updateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(restaurant.latitude, restaurant.longitude),
          RestaurantMarkerLayer.individualFocusZoom,
        ),
        fitCameraIntent,
      );
      return;
    }

    final fit = RestaurantMapCamera.fit(
      markers,
      size: _mapViewportSize ?? MediaQuery.sizeOf(context),
      padding: EdgeInsets.fromLTRB(
        48,
        widget.padding.top + 36,
        48,
        widget.padding.bottom + 48,
      ),
      minimumZoom: widget.region.minimumZoom,
      maximumZoom: widget.region.maximumZoom,
    );
    await _updateCamera(
      CameraUpdate.newLatLngZoom(fit.target, fit.zoom),
      fitCameraIntent,
    );
  }

  void _onRestaurantMarkerTapped(
    Point<double> point,
    LatLng _,
    String featureId,
    String layerId,
    Annotation? _,
  ) {
    if (!RestaurantMarkerLayer.contains(layerId)) {
      return;
    }
    _dismissAttributionNotice();
    final intent = ++_cameraIntent;
    unawaited(_resolveFeatureTap(point, featureId, layerId, intent));
  }

  Future<void> _resolveFeatureTap(
    Point<double> point,
    String featureId,
    String layerId,
    int intent,
  ) async {
    final controller = _mapController;
    if (controller == null || !_isMarkerLayerReady) return;
    final sourceRevision = _sourceRevision;
    bool current() =>
        _isCurrentCameraIntent(intent) &&
        _mapController == controller &&
        sourceRevision == _sourceRevision;
    try {
      final isCluster = RestaurantMarkerLayer.isCluster(layerId);
      final features = await controller.queryRenderedFeatures(
        point,
        isCluster
            ? [
                RestaurantMarkerLayer.clusterLayerId,
                RestaurantMarkerLayer.clusterHitLayerId,
              ]
            : RestaurantMarkerLayer.interactiveLayerIds,
        isCluster
            ? const ['has', 'point_count']
            : const [
                '!',
                ['has', 'point_count'],
              ],
      );
      if (!mounted || !current()) return;
      if (!isCluster) {
        final places = _placesFromFeatures(features);
        final tapped = _visibleRestaurantMarkers[int.tryParse(featureId)];
        if (tapped != null &&
            !places.any((place) => place.markerId == tapped.markerId)) {
          places.insert(0, tapped);
        }
        if (places.length > 1) {
          await _showPlacePicker(places, intent);
        } else if (places.isNotEmpty) {
          _setSelection(places.single, notify: true);
        }
        return;
      }
      if (features.isEmpty) return;
      final feature = features.first as Map;
      final properties = feature['properties'] as Map;
      final clusterId = (properties['cluster_id'] as num).toInt();
      final count = (properties['point_count'] as num).toInt();
      final values = await Future.wait<Object>([
        controller.getClusterExpansionZoom(
          RestaurantMarkerLayer.sourceId,
          clusterId,
        ),
        controller.getClusterLeaves(
          RestaurantMarkerLayer.sourceId,
          clusterId,
          limit: count,
        ),
      ]);
      if (!mounted || !current()) return;
      final places = _placesFromFeatures(values[1] as List);
      if (places.isEmpty) return;
      _setSelection(null, notify: true);
      // Co-located venues cannot become distinct even at maximum zoom.
      if (places.length > 1 &&
          places.every(
            (place) => RestaurantMapCamera.overlap(
              places.first,
              place,
              widget.region.maximumZoom,
            ),
          )) {
        await _showPlacePicker(places, intent);
        return;
      }
      final expansionZoom = (values[0] as int).toDouble();
      final minimumZoom = max(
        _currentZoom,
        expansionZoom + 0.25,
      ).clamp(widget.region.minimumZoom, widget.region.maximumZoom).toDouble();
      final fit = RestaurantMapCamera.fit(
        places,
        size: _mapViewportSize ?? MediaQuery.sizeOf(context),
        padding: EdgeInsets.fromLTRB(
          48,
          widget.padding.top + 36,
          48,
          widget.padding.bottom + 48,
        ),
        minimumZoom: minimumZoom,
        maximumZoom: widget.region.maximumZoom,
      );
      // Fit the actual leaves when they can all be shown individually. A wide
      // cluster may span more than one screen: use its native split zoom then.
      await _updateCamera(
        CameraUpdate.newLatLngZoom(fit.target, fit.zoom),
        intent,
      );
    } catch (error) {
      if (!current()) return;
      // A source may have been reclustered between the hit test and lookup.
      debugPrint('Unable to resolve restaurant map tap: $error');
      final restaurant = _visibleRestaurantMarkers[int.tryParse(featureId)];
      if (!RestaurantMarkerLayer.isCluster(layerId) && restaurant != null) {
        _setSelection(restaurant, notify: true);
      }
    }
  }

  List<RestaurantMapMarker> _placesFromFeatures(List features) {
    final places = <int, RestaurantMapMarker>{};
    for (final feature in features.whereType<Map>()) {
      final properties = feature['properties'];
      final id = properties is Map
          ? properties['branchId'] ??
                properties['restaurantId'] ??
                feature['id']
          : feature['id'];
      final place =
          _visibleRestaurantMarkers[id is num
              ? id.toInt()
              : int.tryParse('$id')];
      if (place != null) places[place.markerId] = place;
    }
    return places.values.toList();
  }

  Future<void> _showPlacePicker(
    List<RestaurantMapMarker> places,
    int intent,
  ) async {
    if (!_isCurrentCameraIntent(intent) || _isPlacePickerOpen) return;
    _isPlacePickerOpen = true;
    final languageCode = Localizations.localeOf(context).languageCode;
    try {
      final selected = await showModalBottomSheet<RestaurantMapMarker>(
        context: context,
        showDragHandle: true,
        sheetAnimationStyle: ThurayaMotion.reduce(context)
            ? AnimationStyle.noAnimation
            : null,
        backgroundColor: context.colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(HomeDesign.sheetRadius),
          ),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppLocalizations.of(context).chooseRestaurant,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: places.length,
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return ListTile(
                      key: ValueKey('map-place-choice-${place.markerId}'),
                      leading: Icon(
                        HomeDesign.placeIcon(place.placeType),
                        color: context.colors.textSecondary,
                      ),
                      trailing: place.hasThurayaStar
                          ? const ThurayaStarBadge(
                              hasThurayaStar: true,
                              variant: ThurayaStarBadgeVariant.iconOnly,
                            )
                          : null,
                      title: Text(place.localizedName(languageCode)),
                      subtitle:
                          place.localizedNeighborhood(languageCode).isEmpty
                          ? null
                          : Text(place.localizedNeighborhood(languageCode)),
                      onTap: () => Navigator.of(context).pop(place),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
      if (selected != null && _isCurrentCameraIntent(intent)) {
        _setSelection(selected, notify: true);
      }
    } finally {
      _isPlacePickerOpen = false;
    }
  }

  void _setSelection(RestaurantMapMarker? restaurant, {bool notify = false}) {
    if (!mounted) return;
    final changed = _selectedRestaurant?.markerId != restaurant?.markerId;
    _selectionAnimation.stop();
    _pendingSelectionScale = null;
    final revision = ++_selectionRevision;
    final intent = restaurant == null ? _cameraIntent : ++_cameraIntent;
    _selectionIntent = restaurant == null ? null : intent;
    _needsSelectionFocus = restaurant != null && !_isMarkerLayerReady;
    setState(() => _selectedRestaurant = restaurant);
    if (notify) widget.onSelectedRestaurantChanged?.call(restaurant);
    final controller = _mapController;
    if (controller != null && _isMarkerLayerReady) {
      final languageCode = Localizations.localeOf(context).languageCode;
      unawaited(
        _writeLayers(() async {
          if (_mapController != controller || revision != _selectionRevision) {
            return;
          }
          await RestaurantMarkerLayer.updateSelected(
            controller,
            restaurant,
            languageCode,
          );
          if (!mounted || revision != _selectionRevision) return;
          if (restaurant != null) {
            final animate = changed && !ThurayaMotion.reduce(context);
            await RestaurantMarkerLayer.updateSelectedScale(
              controller,
              animate ? 1 : RestaurantMarkerLayer.selectedScale,
              _markerImagePixelRatio,
            );
            if (mounted && revision == _selectionRevision && animate) {
              _selectionAnimation.forward(from: 0);
            }
          }
        }),
      );
      if (restaurant != null) {
        unawaited(_updateCamera(_selectionCameraUpdate(restaurant), intent));
      }
    }
  }

  CameraUpdate _selectionCameraUpdate(RestaurantMapMarker restaurant) {
    final zoom = max(
      _currentZoom,
      RestaurantMarkerLayer.individualFocusZoom,
    ).clamp(widget.region.minimumZoom, widget.region.maximumZoom).toDouble();
    final size = _mapViewportSize;
    final center = LatLng(restaurant.latitude, restaurant.longitude);
    if (size == null || !widget.showOverlays) {
      return CameraUpdate.newLatLngZoom(center, zoom);
    }

    // A compact preview can obscure the screen center on short phones.
    final overlap =
        widget.padding.bottom +
        _previewSheetInset +
        _previewSheetHeight +
        AppSpacing.lg -
        size.height / 2;
    if (overlap <= 0) return CameraUpdate.newLatLngZoom(center, zoom);
    final fit = RestaurantMapCamera.fit(
      [restaurant],
      size: size,
      padding: EdgeInsets.only(bottom: min(overlap * 2, size.height * .5)),
      minimumZoom: zoom,
      maximumZoom: zoom,
    );
    return CameraUpdate.newLatLngZoom(fit.target, zoom);
  }

  /// The measured sheet, never less than its height at the default text size.
  double get _previewSheetHeight =>
      max(RestaurantMapPreviewCard.peekHeight, _previewHeight ?? 0);

  // Enlarged text makes the sheet taller than the estimate used when the pin
  // was tapped. Refocus once it is measured, unless the map was moved since.
  void _onPreviewHeightChanged(int markerId, double height) {
    if (!mounted || _selectedRestaurant?.markerId != markerId) return;
    final previous = _previewSheetHeight;
    _previewHeight = height;
    if ((_previewSheetHeight - previous).abs() < 1) return;
    final selected = _selectedRestaurant!;
    final intent = _selectionIntent;
    if (intent == null ||
        !_isMarkerLayerReady ||
        !_isCurrentCameraIntent(intent)) {
      return;
    }
    unawaited(_updateCamera(_selectionCameraUpdate(selected), intent));
  }

  // The id is captured at build time: the report arrives after the frame, when
  // the preview may already be dismissed.
  ValueChanged<double> _previewHeightReporter(int markerId) =>
      (height) => _onPreviewHeightChanged(markerId, height);

  void _onSelectionAnimationTick() {
    if (!_isMarkerLayerReady || _selectedRestaurant == null) return;
    _pendingSelectionScale =
        1 +
        (RestaurantMarkerLayer.selectedScale - 1) *
            RestaurantMarkerLayer.selectionCurve.transform(
              _selectionAnimation.value,
            );
    if (!_isWritingSelectionScale) unawaited(_flushSelectionScale());
  }

  // Coalesce frames while the platform channel is busy. There is at most one
  // pending scale write; camera updates and the full source are never animated.
  Future<void> _flushSelectionScale() async {
    _isWritingSelectionScale = true;
    try {
      while (mounted && _pendingSelectionScale != null) {
        final scale = _pendingSelectionScale!;
        final revision = _selectionRevision;
        final controller = _mapController;
        _pendingSelectionScale = null;
        if (controller == null) break;
        await _writeLayers(() async {
          if (_mapController != controller ||
              !_isMarkerLayerReady ||
              revision != _selectionRevision) {
            return;
          }
          await RestaurantMarkerLayer.updateSelectedScale(
            controller,
            scale,
            _markerImagePixelRatio,
          );
        });
      }
    } catch (error) {
      debugPrint('Unable to animate selected restaurant marker: $error');
    } finally {
      _isWritingSelectionScale = false;
    }
  }

  void _dismissRestaurantPreview() {
    if (_selectedRestaurant != null) {
      _cameraIntent++;
      _setSelection(null, notify: true);
    }
  }

  void _onMapTapped(Point<double> _, LatLng _) {
    _dismissAttributionNotice();
    _cameraIntent++;
    _dismissRestaurantPreview();
  }

  void _dismissAttributionNotice() {
    _attributionNoticeTimer?.cancel();
    if (!kIsWeb && mounted && _showAttributionNotice) {
      setState(() => _showAttributionNotice = false);
    }
  }

  void _openSelectedRestaurantDetails(RestaurantDetailsDto details) {
    if (_isOpeningRestaurantDetails || !mounted) {
      return;
    }

    _isOpeningRestaurantDetails = true;
    unawaited(
      Navigator.of(context)
          .pushNamed(
            AppRouteNames.restaurantDetailsFor(
              details.id,
              branchId: details.branch?.id,
            ),
            arguments: details.branch == null
                ? details
                : RestaurantTarget(
                    details.id,
                    details.branch!.id,
                    origin: _origin,
                    details: details,
                  ),
          )
          .whenComplete(() => _isOpeningRestaurantDetails = false),
    );
  }

  Future<void> _moveToCurrentLocation() async {
    if (_isLocating || _mapController == null) {
      return;
    }

    setState(() => _isLocating = true);
    final intent = ++_cameraIntent;

    try {
      final coordinates = await widget.locationService.getCurrentCoordinates();
      if (!mounted || !_isCurrentCameraIntent(intent)) {
        return;
      }

      if (!widget.region.contains(
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
      )) {
        final localizations = AppLocalizations.of(context);
        final languageCode = Localizations.localeOf(context).languageCode;
        _showMapMessage(
          localizations.serviceAvailableInRegion(
            widget.region.localizedName(languageCode),
          ),
        );
        return;
      }

      _origin = coordinates;
      widget.onLocation?.call(coordinates);
      // Use one absolute, non-animated update. On iOS, animateCamera uses a
      // fly-to transition that can be interrupted or advance only partway,
      // making repeated taps appear necessary after the map has been panned.
      await _updateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(coordinates.latitude, coordinates.longitude),
          widget.region.currentLocationZoom,
        ),
        intent,
        animate: false,
      );
    } on CurrentLocationException catch (error) {
      if (mounted) {
        _handleLocationFailure(error.failure);
      }
    } catch (_) {
      if (mounted) {
        _showMapMessage(AppLocalizations.of(context).locationUnavailable);
      }
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _handleLocationFailure(CurrentLocationFailure failure) {
    final localizations = AppLocalizations.of(context);

    switch (failure) {
      case CurrentLocationFailure.servicesDisabled:
        _showMapMessage(
          localizations.locationServicesDisabled,
          icon: Icons.location_disabled_rounded,
          action: () {
            unawaited(widget.locationService.openLocationSettings());
          },
        );
      case CurrentLocationFailure.permissionDenied:
        _showMapMessage(
          localizations.locationPermissionDenied,
          icon: Icons.location_disabled_rounded,
        );
      case CurrentLocationFailure.permissionDeniedForever:
        _showMapMessage(
          localizations.locationPermissionPermanentlyDenied,
          icon: Icons.location_disabled_rounded,
          action: () {
            unawaited(widget.locationService.openAppSettings());
          },
        );
      case CurrentLocationFailure.unavailable:
        _showMapMessage(
          localizations.locationUnavailable,
          icon: Icons.location_searching_rounded,
        );
    }
  }

  void _showMapMessage(
    String message, {
    VoidCallback? action,
    IconData icon = Icons.info_outline_rounded,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context);
    final colors = context.colors;

    // A light floating card that sits above the location and Map/List row
    // instead of covering it, and closes by itself even with an action.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          persist: false,
          duration: const Duration(seconds: 5),
          backgroundColor: colors.surfaceRaised,
          elevation: identical(colors, AppColors.dark) ? 0 : 4,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: identical(colors, AppColors.dark)
                ? BorderSide(color: colors.panelBorder)
                : BorderSide.none,
          ),
          margin: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            // The Scaffold already lifts it above the bottom bar.
            HomeDesign.mapControlsInset + HomeDesign.target + AppSpacing.xs,
          ),
          content: Row(
            children: [
              Icon(icon, size: 20, color: colors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  textAlign: TextAlign.start,
                  style: context.styles.supporting.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          action: action == null
              ? null
              : SnackBarAction(
                  label: localizations.settings,
                  textColor: colors.primary,
                  onPressed: action,
                ),
        ),
      );
  }

  @override
  void dispose() {
    _selectionAnimation.dispose();
    _markerDebounce?.cancel();
    _attributionNoticeTimer?.cancel();
    _markerRequestGeneration++;
    _mapController?.onFeatureTapped.remove(_onRestaurantMarkerTapped);
    if (_ownsRestaurantMapService) {
      _restaurantMapService.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regionBounds = widget.region.bounds;

    return LayoutBuilder(
      builder: (context, constraints) {
        _mapViewportSize = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder<String>(
              future: _mapStyle,
              builder: (context, snapshot) {
                if (!snapshot.hasData &&
                    snapshot.connectionState != ConnectionState.done) {
                  return ColoredBox(color: context.colors.mapCanvas);
                }

                if (snapshot.hasError) {
                  FlutterError.reportError(
                    FlutterErrorDetails(
                      exception: snapshot.error!,
                      stack: snapshot.stackTrace,
                      library: 'Thuraya map style loader',
                      context: ErrorDescription(
                        'while preparing localized map styling',
                      ),
                    ),
                  );
                }

                return Listener(
                  onPointerDown: _onMapPointerDown,
                  onPointerSignal: (_) => _cameraIntent++,
                  child: MapLibreMap(
                    key: const ValueKey('home-map'),
                    annotationOrder: const [],
                    styleString: snapshot.data ?? ThurayaMap.customStyleAsset,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        widget.region.centerLatitude,
                        widget.region.centerLongitude,
                      ),
                      zoom: widget.region.initialZoom,
                    ),
                    cameraTargetBounds: CameraTargetBounds(
                      LatLngBounds(
                        southwest: LatLng(
                          regionBounds.southwestLatitude,
                          regionBounds.southwestLongitude,
                        ),
                        northeast: LatLng(
                          regionBounds.northeastLatitude,
                          regionBounds.northeastLongitude,
                        ),
                      ),
                    ),
                    minMaxZoomPreference: MinMaxZoomPreference(
                      widget.region.minimumZoom,
                      widget.region.maximumZoom,
                    ),
                    onMapCreated: _onMapCreated,
                    onStyleLoadedCallback: _onStyleLoaded,
                    onCameraMove: _onCameraMove,
                    onCameraIdle: _onCameraIdle,
                    // Native platforms only emit camera positions when enabled.
                    // Keep selection/cluster zoom based on the user's actual view.
                    trackCameraPosition: true,
                    onMapClick: _onMapTapped,
                    featureTapsTriggersMapClick: false,
                    scrollGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                    doubleClickZoomEnabled: true,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    compassEnabled: false,
                    // The custom Thuraya location button below owns this interaction.
                    // Enabling MapLibre's native location UI creates a second
                    // location control/indicator on iOS.
                    myLocationEnabled: false,
                    myLocationTrackingMode: MyLocationTrackingMode.none,
                    logoEnabled: false,
                    // GL JS ignores the button margin; web/index.html lifts
                    // its credits above the dock instead.
                    attributionButtonPosition:
                        AttributionButtonPosition.bottomLeft,
                    attributionButtonMargins: Point(
                      8,
                      widget.padding.bottom + 8,
                    ),
                    // Native MapLibre opens the provider links from its (i)
                    // button, kept quiet so it doesn't compete with the map.
                    attributionButtonColor: context.colors.textSecondary,
                  ),
                );
              },
            ),
            // Full credits show for five seconds, then fold into the native
            // (i) button, which keeps every source and licence link.
            if (!kIsWeb &&
                widget.showOverlays &&
                _showAttributionNotice &&
                _selectedRestaurant == null)
              Positioned(
                left: 44,
                right: 68,
                bottom: widget.padding.bottom + 8,
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    // Plain credit text with a halo in the page color, so it
                    // stays readable on the map without a floating pill.
                    child: Material(
                      key: const ValueKey('map-attribution-notice'),
                      type: MaterialType.transparency,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Text(
                          '© OpenMapTiles.org · © OpenStreetMap',
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.center,
                          style: context.styles.caption.copyWith(
                            color: context.colors.textSecondary,
                            shadows: [
                              for (final offset in const [
                                Offset(-1, 0),
                                Offset(1, 0),
                                Offset(0, -1),
                                Offset(0, 1),
                              ])
                                Shadow(
                                  color: context.colors.background,
                                  offset: offset,
                                  blurRadius: 2,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.showOverlays && _selectedRestaurant == null)
              Positioned(
                bottom: widget.padding.bottom + HomeDesign.mapControlsInset,
                right: 14,
                // A 48 px circle, matching the floating Map/List button: a soft
                // shadow in light mode, a hairline in dark mode.
                child: Material(
                  key: const ValueKey('home-current-location'),
                  color: context.colors.surfaceRaised,
                  elevation: identical(context.colors, AppColors.dark) ? 0 : 3,
                  shadowColor: context.colors.shadow,
                  shape: CircleBorder(
                    side: identical(context.colors, AppColors.dark)
                        ? BorderSide(color: context.colors.panelBorder)
                        : BorderSide.none,
                  ),
                  child: IconButton(
                    tooltip: _isLocating
                        ? l10n.locatingCurrentLocation
                        : l10n.currentLocation,
                    onPressed: _isLocating || _mapController == null
                        ? null
                        : _moveToCurrentLocation,
                    icon: _isLocating
                        ? SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.colors.primary,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded, size: 21),
                    style: IconButton.styleFrom(
                      foregroundColor: context.colors.primary,
                      minimumSize: const Size.square(HomeDesign.target),
                      shape: const CircleBorder(),
                    ),
                  ),
                ),
              ),
            PositionedDirectional(
              start: AppSpacing.md,
              end: AppSpacing.md,
              top: widget.padding.top + AppSpacing.xs,
              bottom: widget.padding.bottom + _previewSheetInset,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Visibility(
                  visible: widget.showOverlays,
                  maintainState: true,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: RestaurantMapPreviewCard.maxWidth,
                    ),
                    child: AnimatedSwitcher(
                      duration: ThurayaMotion.duration(
                        context,
                        ThurayaMotion.surface,
                      ),
                      reverseDuration: ThurayaMotion.duration(
                        context,
                        ThurayaMotion.selection,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          for (final child in previous)
                            IgnorePointer(
                              child: ExcludeSemantics(child: child),
                            ),
                          ?current,
                        ],
                      ),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: animation.drive(
                            Tween(
                              begin: const Offset(0, .04),
                              end: Offset.zero,
                            ),
                          ),
                          child: child,
                        ),
                      ),
                      child: _selectedRestaurant == null
                          ? const SizedBox.shrink(
                              key: ValueKey('restaurant-preview-empty'),
                            )
                          : SingleChildScrollView(
                              key: ValueKey(
                                'restaurant-preview-${_selectedRestaurant!.markerId}',
                              ),
                              primary: false,
                              child: _HeightReporter(
                                onHeight: _previewHeightReporter(
                                  _selectedRestaurant!.markerId,
                                ),
                                child: RestaurantMapPreview(
                                  restaurant: _selectedRestaurant!,
                                  detailsService:
                                      widget.restaurantDetailsService,
                                  onTap: _openSelectedRestaurantDetails,
                                  onClose: _dismissRestaurantPreview,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Reports its child's height after each layout that changes it.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const _HeightReporter({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightReporter renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox {
  _RenderHeightReporter(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}
