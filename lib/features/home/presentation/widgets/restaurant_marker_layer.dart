import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_images.dart';

/// Shared native sprites and clustered GeoJSON keep hundreds of POIs off the
/// Flutter widget tree. Selection changes only a tiny source and layer filters.
abstract final class RestaurantMarkerLayer {
  static const sourceId = 'thuraya-restaurants-source';
  static const selectedSourceId = 'thuraya-selected-restaurant-source';
  static const clusterLayerId = 'thuraya-restaurant-clusters-layer';
  static const clusterHitLayerId = 'thuraya-restaurant-clusters-hit-layer';
  static const clusterCountLayerId = 'thuraya-restaurant-cluster-count-layer';
  static const pointLayerId = 'thuraya-restaurant-points-layer';
  static const selectedLayerId = 'thuraya-selected-restaurant-point-layer';
  static const _pointHitLayerId = 'thuraya-restaurant-point-hit-layer';
  static const _pointLabelLayerId = 'thuraya-restaurant-point-label-layer';
  static const interactiveLayerIds = [
    clusterLayerId,
    clusterHitLayerId,
    pointLayerId,
    selectedLayerId,
    _pointHitLayerId,
  ];
  static const clusterMaxZoom = 14.0;
  static const individualFocusZoom = 15.5;
  static const selectedScale = 1.16;
  static const selectionDuration = ThurayaMotion.selection;
  static const selectionCurve = Curves.easeOutCubic;
  static const pinAnchor = Offset(0.5, 0.95);
  static const clusterAnchor = Offset(0.5, 0.5);
  static const _clusterFilter = <Object>['has', 'point_count'];
  static const _pointFilter = <Object>[
    '!',
    ['has', 'point_count'],
  ];

  static Future<void> install(
    MapLibreMapController controller, {
    double imagePixelRatio = 1,
    AppColors colors = AppColors.light,
  }) async {
    // Native renders inline images at their intrinsic size. Match their
    // density to the display, independently of the 3x marker artwork.
    final images = await RestaurantMarkerImages.load(
      digitScale: imagePixelRatio,
      colors: colors,
    );
    for (final image in images.entries) {
      if (!kIsWeb ||
          !image.key.startsWith(RestaurantMarkerImages.digitPrefix)) {
        await controller.addImage(image.key, image.value);
      }
    }
    await controller.addSource(
      sourceId,
      GeojsonSourceProperties(
        data: featureCollection(const [], 'en'),
        cluster: true,
        clusterRadius: 54,
        clusterMaxZoom: clusterMaxZoom,
        // This sum is computed recursively by the native cluster engine, from
        // the backend's active official badge, independently of all ratings.
        clusterProperties: const {
          'thurayaStarCount': [
            '+',
            ['get', 'thurayaStarCount'],
          ],
        },
        maxzoom: 18,
      ),
    );
    await controller.addGeoJsonSource(
      selectedSourceId,
      featureCollection(const [], 'en'),
    );
    await controller.addCircleLayer(
      sourceId,
      clusterHitLayerId,
      const CircleLayerProperties(
        circleRadius: 24,
        circleColor: '#000666',
        circleOpacity: 0.01,
      ),
      filter: _clusterFilter,
      enableInteraction: true,
    );
    final clusterIconScale =
        imagePixelRatio / RestaurantMarkerImages.rasterScale;
    await controller.addSymbolLayer(
      sourceId,
      clusterLayerId,
      SymbolLayerProperties(
        iconImage: const [
          'case',
          [
            '>',
            ['get', 'thurayaStarCount'],
            0,
          ],
          RestaurantMarkerImages.clusterWithStar,
          RestaurantMarkerImages.cluster,
        ],
        iconSize: [
          'step',
          ['get', 'point_count'],
          clusterIconScale,
          10,
          clusterIconScale * 1.14,
          100,
          clusterIconScale * 1.28,
          1000,
          clusterIconScale * 1.4,
        ],
        iconAnchor: 'center',
        iconPitchAlignment: 'viewport',
        iconRotationAlignment: 'viewport',
        iconAllowOverlap: true,
        // Clusters always draw, and map labels underneath move aside.
        iconIgnorePlacement: false,
      ),
      filter: _clusterFilter,
      enableInteraction: true,
    );
    await controller.addSymbolLayer(
      sourceId,
      clusterCountLayerId,
      SymbolLayerProperties(
        textField: kIsWeb ? _countString : clusterCountField,
        // GL JS sizes inline images differently from Native. Use its normal
        // text path on Web and keep the locally rendered digits on mobile.
        textFont: kIsWeb
            ? const ['Noto Sans Bold']
            : const ['Noto Sans Regular'],
        textSize: kIsWeb
            ? const [
                'step',
                ['get', 'point_count'],
                14,
                1000,
                12,
                100000,
                9,
              ]
            : RestaurantMarkerImages.digitHeight,
        textAnchor: 'center',
        // MapLibre centers the inline text line, including the image padding
        // and baseline. Align the visible IBM Plex digits with the circle.
        textTranslate: kIsWeb ? null : const [-1.0, 2.5],
        textTranslateAnchor: 'viewport',
        textJustify: 'center',
        textMaxWidth: 100,
        textPadding: 0,
        textColor: _mapColor(colors.primary),
        textPitchAlignment: 'viewport',
        textRotationAlignment: 'viewport',
        textAllowOverlap: true,
        textIgnorePlacement: true,
      ),
      filter: _clusterFilter,
      enableInteraction: false,
    );
    // Provide a 48px tap target around the coordinate and make
    // the whole visible pin tappable as well (its body is above the coordinate).
    await controller.addCircleLayer(
      sourceId,
      _pointHitLayerId,
      const CircleLayerProperties(
        circleRadius: 24,
        circleColor: '#000666',
        circleOpacity: 0.01,
      ),
      filter: _pointFilter,
      enableInteraction: true,
    );
    await controller.addSymbolLayer(
      sourceId,
      pointLayerId,
      pinProperties(imagePixelRatio: imagePixelRatio),
      filter: _pointFilter,
      enableInteraction: true,
    );
    await controller.addSymbolLayer(
      selectedSourceId,
      selectedLayerId,
      pinProperties(
        imagePixelRatio: imagePixelRatio,
        selected: true,
        scale: selectedScale,
      ),
      enableInteraction: true,
    );
    // Venue names sit above the pins: MapLibre places the top layer first,
    // so a name keeps its spot beside its pin and map labels avoid both.
    await controller.addSymbolLayer(
      sourceId,
      _pointLabelLayerId,
      SymbolLayerProperties(
        symbolPlacement: 'point',
        symbolSortKey: const ['get', 'sortKey'],
        textField: const ['get', 'name'],
        textFont: const ['Noto Sans Regular'],
        textSize: const [
          'interpolate',
          ['linear'],
          ['zoom'],
          9.5,
          12,
          13,
          13,
          16,
          14,
        ],
        textMaxWidth: 12,
        textLineHeight: 1.1,
        textJustify: 'auto',
        textVariableAnchor: const ['left', 'right', 'top', 'bottom'],
        textRadialOffset: 1.6,
        textPadding: 3,
        textAllowOverlap: false,
        textIgnorePlacement: false,
        textColor: _mapColor(colors.textPrimary),
        textHaloColor: _mapColor(colors.surfaceRaised),
        textHaloWidth: 1.6,
        textHaloBlur: 0.35,
      ),
      filter: _pointFilter,
      minzoom: 15,
      enableInteraction: false,
    );
  }

  @visibleForTesting
  static SymbolLayerProperties pinProperties({
    double imagePixelRatio = 1,
    bool selected = false,
    double scale = 1,
  }) => SymbolLayerProperties(
    iconImage: ['get', selected ? 'selectedMarkerImage' : 'markerImage'],
    iconSize: scale * imagePixelRatio / RestaurantMarkerImages.rasterScale,
    // MapLibre has named anchors. Bottom-center + a 5% canvas offset is
    // exactly (0.5, 0.95); icon-offset scales with icon-size, keeping the same
    // geographic anchor throughout the bottom-origin selection animation.
    iconAnchor: 'bottom',
    iconOffset: [
      0,
      RestaurantMarkerImages.imageSize *
          (1 - pinAnchor.dy) *
          RestaurantMarkerImages.rasterScale /
          imagePixelRatio,
    ],
    iconPitchAlignment: 'viewport',
    iconRotationAlignment: 'viewport',
    iconAllowOverlap: true,
    // Pins always draw, and map labels underneath move aside.
    iconIgnorePlacement: false,
  );

  static bool contains(String layerId) => interactiveLayerIds.contains(layerId);
  static bool isCluster(String layerId) =>
      layerId == clusterLayerId || layerId == clusterHitLayerId;

  static Future<void> update(
    MapLibreMapController controller,
    List<RestaurantMapMarker> restaurants,
    String languageCode,
  ) => controller.setGeoJsonSource(
    sourceId,
    featureCollection(restaurants, languageCode),
  );

  static Future<void> updateSelected(
    MapLibreMapController controller,
    RestaurantMapMarker? restaurant,
    String languageCode,
  ) async {
    await controller.setGeoJsonSource(
      selectedSourceId,
      featureCollection(
        restaurant == null ? const [] : [restaurant],
        languageCode,
      ),
    );
    // Avoid a second default pin underneath the selected artwork. This does
    // not remove the venue from the clustered source or change cluster counts.
    await controller.setFilter(
      pointLayerId,
      restaurant == null
          ? _pointFilter
          : [
              'all',
              _pointFilter,
              [
                '!=',
                ['get', 'branchId'],
                restaurant.markerId,
              ],
            ],
    );
  }

  static Future<void> updateSelectedScale(
    MapLibreMapController controller,
    double scale,
    double imagePixelRatio,
  ) => controller.setLayerProperties(
    selectedLayerId,
    // A partial write is essential: SymbolLayerProperties serializes nulls on
    // updates, which would reset the sprite, anchor and overlap configuration.
    _MarkerScaleProperties(
      scale * imagePixelRatio / RestaurantMarkerImages.rasterScale,
    ),
  );

  @visibleForTesting
  static String markerImage(
    RestaurantMapMarker restaurant, {
    bool selected = false,
  }) {
    if (restaurant.hasThurayaStar) {
      return switch ((restaurant.placeType, selected)) {
        (RestaurantMapPlaceType.cafe, false) => RestaurantMarkerImages.cafeStar,
        (RestaurantMapPlaceType.cafe, true) =>
          RestaurantMarkerImages.cafeStarSelected,
        (_, false) => RestaurantMarkerImages.thurayaStar,
        (_, true) => RestaurantMarkerImages.restaurantStarSelected,
      };
    }
    return switch ((restaurant.placeType, selected)) {
      (RestaurantMapPlaceType.cafe, false) => RestaurantMarkerImages.cafe,
      (RestaurantMapPlaceType.cafe, true) =>
        RestaurantMarkerImages.cafeSelected,
      (_, false) => RestaurantMarkerImages.restaurant,
      (_, true) => RestaurantMarkerImages.restaurantSelected,
    };
  }

  @visibleForTesting
  static Map<String, dynamic> featureCollection(
    List<RestaurantMapMarker> restaurants,
    String languageCode,
  ) => <String, dynamic>{
    'type': 'FeatureCollection',
    'features': [
      for (final restaurant in restaurants)
        <String, dynamic>{
          'type': 'Feature',
          'id': restaurant.markerId,
          'geometry': <String, dynamic>{
            'type': 'Point',
            'coordinates': [restaurant.longitude, restaurant.latitude],
          },
          'properties': <String, dynamic>{
            'restaurantId': restaurant.id,
            'branchId': restaurant.markerId,
            'name': restaurant.localizedName(languageCode),
            'placeType': restaurant.placeType.name,
            'sortKey': restaurant.hasThurayaStar ? 0 : 1,
            'thurayaStarCount': restaurant.hasThurayaStar ? 1 : 0,
            'markerImage': markerImage(restaurant),
            'selectedMarkerImage': markerImage(restaurant, selected: true),
          },
        },
    ],
  };

  static const _countString = [
    'to-string',
    ['get', 'point_count'],
  ];
  static const _countLength = ['length', _countString];

  /// Use the full count, including 100+, without count-specific image buffers.
  /// Native cluster counts are uint32, so ten digits cover their entire range.
  @visibleForTesting
  static List<Object> get clusterCountField => [
    'case',
    for (var length = 1; length < 10; length++) ...[
      ['==', _countLength, length],
      _formattedDigits(length),
    ],
    _formattedDigits(10),
  ];

  static List<Object> _formattedDigits(int length) => [
    'format',
    for (var index = 0; index < length; index++) ...[
      [
        'image',
        [
          'concat',
          RestaurantMarkerImages.digitPrefix,
          ['slice', _countString, index, index + 1],
        ],
      ],
      <String, Object>{},
    ],
  ];

  static String _mapColor(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}

class _MarkerScaleProperties implements LayerProperties {
  const _MarkerScaleProperties(this.scale);
  final double scale;

  @override
  Map<String, dynamic> toJson({bool skipNulls = true}) => {'icon-size': scale};
}
