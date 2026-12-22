import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/app.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_theme_controller.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/presentation/widgets/thuraya_map.dart';
import 'package:thuraya/features/home/services/thuraya_map_style_loader.dart';
import 'package:thuraya/features/restaurants/data/mock_restaurants.dart';
import 'package:thuraya/features/restaurants/models/restaurant.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

import 'features/home/map_style_setup.dart';

Future<void> _prepareEnglishMap(WidgetTester tester) async {
  // The localized style reads an asset outside the test's fake clock.
  rootBundle.evict(ThurayaMap.customStyleAsset);
  await tester.runAsync(
    () => ThurayaMapStyleLoader.loadForCurrentPlatform(
      styleAsset: ThurayaMap.customStyleAsset,
      languageCode: 'en',
    ),
  );
}

// Arabic in the light theme: the native PBF glyph path, so Android shapes and
// orders Arabic labels, with the light colors.
final _arabicLightStyle = allOf(
  contains('tiles.openfreemap.org/fonts/'),
  isNot(contains('font-faces')),
  isNot(contains('#0D1021')),
);

void main() {
  prepareArabicMapStyle();
  TestWidgetsFlutterBinding.ensureInitialized();

  const mapChannel = MethodChannel('plugins.flutter.io/maplibre_gl_0');
  late MapLibrePlatform Function() previousMapPlatformFactory;

  final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
  setUp(() async {
    dispatcher.localesTestValue = const [Locale('ar')];
    previousMapPlatformFactory = MapLibrePlatform.createInstance;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapChannel, (_) async => null);

    final platform = MapLibreMethodChannel();
    await platform.initPlatform(0);
    MapLibrePlatform.createInstance = () => platform;
  });

  tearDown(() {
    dispatcher.clearLocalesTestValue();
    MapLibrePlatform.createInstance = previousMapPlatformFactory;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mapChannel, null);
  });

  testWidgets('follows the device theme until one is chosen', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.runAsync(
      () => ThurayaMapStyleLoader.loadForCurrentPlatform(
        styleAsset: ThurayaMap.customStyleAsset,
        dark: true,
      ),
    );
    FlutterSecureStorage.setMockInitialValues({});
    final theme = AppThemeController();
    addTearDown(theme.dispose);
    await tester.pumpWidget(ThurayaApp(themeController: theme));
    await tester.pumpAndSettle();

    final home = find.byKey(const ValueKey('home-page'));
    final map = find.byKey(const ValueKey('home-map'));
    final mapElement = tester.element(map);
    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
    expect(tester.widget<MapLibreMap>(map).styleString, contains('#0D1021'));
    // The credit is plain text with a halo in the page color.
    Color creditHalo() => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('map-attribution-notice')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .shadows!
        .first
        .color;
    expect(creditHalo(), AppColors.dark.background);

    await theme.select(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);
    expect(creditHalo(), AppColors.light.background);
    expect(tester.element(map), same(mapElement));
    expect(tester.widget<MapLibreMap>(map).styleString, _arabicLightStyle);
    final laterLaunch = AppThemeController();
    addTearDown(laterLaunch.dispose);
    await laterLaunch.restore();
    expect(laterLaunch.value, ThemeMode.light);
  });

  testWidgets('renders the interactive Riyadh MapLibre map on Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final searchHint = find.text('ابحث عن مطعم أو مقهى');
    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('home-brand-logo')), findsOneWidget);
    expect(find.text('ثريا'), findsNothing);
    // The region label and the browsing count are gone from the header.
    expect(find.text('الرياض'), findsNothing);
    expect(find.byKey(const ValueKey('restaurant-result-count')), findsNothing);
    expect(searchHint, findsOneWidget);
    expect(Directionality.of(tester.element(searchHint)), TextDirection.rtl);
    final map = tester.widget<MapLibreMap>(
      find.byKey(const ValueKey('home-map')),
    );
    expect(map.styleString, _arabicLightStyle);
    const riyadh = SupportedMapRegions.riyadh;
    expect(
      map.initialCameraPosition?.target,
      LatLng(riyadh.centerLatitude, riyadh.centerLongitude),
    );
    expect(map.initialCameraPosition?.zoom, riyadh.initialZoom);
    expect(
      map.cameraTargetBounds.bounds,
      LatLngBounds(
        southwest: LatLng(
          riyadh.bounds.southwestLatitude,
          riyadh.bounds.southwestLongitude,
        ),
        northeast: LatLng(
          riyadh.bounds.northeastLatitude,
          riyadh.bounds.northeastLongitude,
        ),
      ),
    );
    expect(map.minMaxZoomPreference.minZoom, riyadh.minimumZoom);
    expect(map.minMaxZoomPreference.maxZoom, riyadh.maximumZoom);
    expect(map.zoomGesturesEnabled, isTrue);
    expect(map.scrollGesturesEnabled, isTrue);
    expect(map.rotateGesturesEnabled, isFalse);
    expect(map.tiltGesturesEnabled, isFalse);
    expect(map.myLocationEnabled, isFalse);
    expect(map.myLocationTrackingMode, MyLocationTrackingMode.none);
    expect(map.attributionButtonPosition, AttributionButtonPosition.bottomLeft);
    expect(map.attributionButtonColor, AppColors.light.textSecondary);
    expect(
      find.byKey(const ValueKey('map-attribution-notice')),
      findsOneWidget,
    );
    expect(find.text('© OpenMapTiles.org · © OpenStreetMap'), findsOneWidget);
    expect(map.onStyleLoadedCallback, isNotNull);
    expect(map.onCameraMove, isNotNull);
    expect(map.onCameraIdle, isNotNull);

    Rect bounds(String key) => tester.getRect(find.byKey(ValueKey(key)));
    final search = bounds('home-search-bar');
    final mapBounds = bounds('home-map');
    final location = bounds('home-current-location');
    final navigation = bounds('thuraya-bottom-navigation');
    expect(search.center.dx, 195);
    // The map runs edge to edge; the search bar floats over it and the map
    // keeps pins and camera fits clear of it.
    expect(mapBounds.top, 0);
    expect(mapBounds.contains(search.center), isTrue);
    expect(
      tester
          .widget<ThurayaMap>(
            find.ancestor(
              of: find.byKey(const ValueKey('home-map')),
              matching: find.byType(ThurayaMap),
            ),
          )
          .padding
          .top,
      greaterThanOrEqualTo(search.bottom),
    );
    // One floating Map/List button, level with the location button.
    final toggle = bounds('results-list-view');
    expect(toggle.center.dx, 195);
    expect(toggle.height, 48);
    expect(toggle.center.dy, location.center.dy);
    expect(toggle.bottom, lessThan(navigation.top));
    expect(location.size, const Size.square(48));
    expect(mapBounds.contains(location.center), isTrue);
    expect(location.bottom, lessThan(navigation.top));
    expect(mapBounds.bottom, 812);
    expect(navigation.left, 20);
    expect(navigation.right, 370);
    expect(navigation.bottom, 812 - 12);
    expect(map.attributionButtonMargins?.y, greaterThan(navigation.height));
    expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);

    Text navigationLabel(String label) => tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('thuraya-bottom-navigation')),
        matching: find.text(label),
      ),
    );
    expect(navigationLabel('الرئيسية').style?.color, AppColors.light.primary);
    expect(
      navigationLabel('الترند').style?.color,
      AppColors.light.textSecondary,
    );
  });

  testWidgets('Home follows the supported English device locale', (
    tester,
  ) async {
    dispatcher.localesTestValue = const [Locale('en', 'US')];
    await _prepareEnglishMap(tester);
    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final search = find.text('Find a restaurant or café');
    expect(search, findsOneWidget);
    expect(Directionality.of(tester.element(search)), TextDirection.ltr);
  });

  testWidgets('language changes retain the root map and routes', (
    tester,
  ) async {
    dispatcher.localesTestValue = const [Locale('fr', 'FR')];
    await _prepareEnglishMap(tester);
    FlutterSecureStorage.setMockInitialValues({});
    final locale = AppLocaleController();
    addTearDown(locale.dispose);
    await tester.pumpWidget(ThurayaApp(localeController: locale));
    await tester.pumpAndSettle();
    final home = find.byKey(const ValueKey('home-page'));
    final map = find.byKey(const ValueKey('home-map'));
    final homeElement = tester.element(home);
    final mapElement = tester.element(map);
    expect(Directionality.of(homeElement), TextDirection.ltr);
    final navigator = Navigator.of(homeElement);
    final field = TextEditingController(text: 'Typed preference');
    addTearDown(field.dispose);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          key: const ValueKey('locale-retained-route'),
          body: Column(
            children: [
              Text(AppLocalizations.of(context).account),
              TextField(controller: field),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final route = find.byKey(const ValueKey('locale-retained-route'));
    final routeElement = tester.element(route);

    await locale.select(AppLanguage.arabic);
    await tester.pumpAndSettle();
    expect(tester.element(route), same(routeElement));
    expect(Directionality.of(routeElement), TextDirection.rtl);
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('Typed preference'), findsOneWidget);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.element(home), same(homeElement));
    expect(tester.element(map), same(mapElement));
    expect(Directionality.of(homeElement), TextDirection.rtl);
    expect(tester.widget<MapLibreMap>(map).styleString, _arabicLightStyle);
    await locale.select(AppLanguage.english);
    await tester.pumpAndSettle();
    expect(tester.element(map), same(mapElement));
    expect(Directionality.of(homeElement), TextDirection.ltr);
    expect(tester.widget<MapLibreMap>(map).styleString, contains('name:en'));
    final restored = AppLocaleController();
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.value, const Locale('en'));
  });

  testWidgets('Home has no overflow on a shorter screen', (tester) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-search-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-map')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('thuraya-bottom-navigation')),
      findsOneWidget,
    );
  });

  testWidgets(
    'dock accommodates enlarged RTL labels and the device bottom inset',
    (tester) async {
      tester.view.physicalSize = const Size(320, 650);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ThurayaApp());
      await tester.pumpAndSettle();

      final dock = find.byKey(const ValueKey('thuraya-bottom-navigation'));
      final home = find.byKey(const ValueKey('navigation-home'));
      final account = find.byKey(const ValueKey('navigation-account'));
      // The device inset (24) is larger than the 12 px minimum gap, so the
      // dock sits on the safe-area edge; the two are not added together.
      expect(tester.getBottomLeft(dock).dy, 650 - 24);
      expect(tester.getTopLeft(dock).dx, 20);
      expect(
        tester.getCenter(home).dx,
        greaterThan(tester.getCenter(account).dx),
      );
      for (final id in [
        'home',
        'trending',
        'wheel',
        'choose-restaurant',
        'account',
      ]) {
        final item = tester.getSize(find.byKey(ValueKey('navigation-$id')));
        expect(item.width, greaterThanOrEqualTo(48));
        expect(item.height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);

      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      expect(dock, findsNothing);
      expect(find.byKey(const ValueKey('home-search-input')), findsOneWidget);
    },
  );

  testWidgets('the dock selection slides on push, replacement, and return', (
    tester,
  ) async {
    dispatcher.localesTestValue = const [Locale('en', 'US')];
    await _prepareEnglishMap(tester);
    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final dock = find.byKey(const ValueKey('thuraya-bottom-navigation'));
    Finder item(String id) => find.descendant(
      of: dock,
      matching: find.byKey(ValueKey('navigation-$id')),
    );
    final selection = find.byKey(
      const ValueKey('thuraya-navigation-selection'),
    );
    final flyingSelection = find.descendant(
      of: find.byKey(const ValueKey('thuraya-navigation-flight')),
      matching: selection,
    );

    for (final (from, to) in [
      ('home', 'trending'),
      ('trending', 'choose-restaurant'),
      ('choose-restaurant', 'home'),
    ]) {
      final start = tester.getCenter(item(from)).dx;
      final end = tester.getCenter(item(to)).dx;
      await tester.tap(item(to));
      await tester.pump();
      await tester.pump();
      expect(flyingSelection, findsOneWidget);
      expect(tester.getCenter(flyingSelection).dx, closeTo(start, 1));

      await tester.pump(ThurayaMotion.surface ~/ 2);
      expect(
        tester.getCenter(flyingSelection).dx,
        closeTo((start + end) / 2, (start - end).abs() * .05),
      );

      await tester.pumpAndSettle();
      expect(tester.getCenter(selection).dx, closeTo(end, 1));
    }
  });

  testWidgets('the dock keeps a 12 px gap, caption labels and a focus ring', (
    tester,
  ) async {
    // Measure labels with the real font, not the square test glyphs.
    await tester.runAsync(() async {
      final tajawal = FontLoader('Tajawal')
        ..addFont(rootBundle.load('assets/fonts/Tajawal-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Tajawal-Medium.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));
      await tajawal.load();
    });
    // 360 wide is the narrowest common Android phone.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    dispatcher.localesTestValue = const [Locale('en', 'US')];
    await _prepareEnglishMap(tester);
    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final dock = find.byKey(const ValueKey('thuraya-bottom-navigation'));
    expect(tester.getBottomLeft(dock).dy, 800 - 12);

    // Every English label fits on one 16 px line at the default text size.
    for (final id in [
      'home',
      'trending',
      'wheel',
      'choose-restaurant',
      'account',
    ]) {
      final text = find.descendant(
        of: find.byKey(ValueKey('navigation-$id')),
        matching: find.byType(Text),
      );
      expect(tester.getSize(text).height, 16, reason: id);
    }

    final label = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('navigation-wheel')),
        matching: find.byType(Text),
      ),
    );
    expect(label.style!.fontSize, 12);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('navigation-wheel')),
        matching: find.byIcon(Icons.pie_chart_outline_rounded),
      ),
      findsOneWidget,
    );

    final trendingBody = find
        .descendant(
          of: find.byKey(const ValueKey('navigation-trending')),
          matching: find.byType(Container),
        )
        .first;
    BoxDecoration? ring() =>
        tester.widget<Container>(trendingBody).foregroundDecoration
            as BoxDecoration?;

    expect(ring(), isNull);
    // Tabbing from the top of Home reaches the search field first, which
    // hides the dock, so focus the item directly as a keyboard user would
    // after tabbing past the page.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    Focus.of(tester.element(trendingBody)).requestFocus();
    await tester.pumpAndSettle();

    final border = ring()!.border! as Border;
    expect(border.top.width, 2);
    expect(border.top.color, AppColors.light.primary);
  });

  testWidgets('the dock respects the reduced-motion setting', (tester) async {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      reduceMotion: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final trending = find.byKey(const ValueKey('navigation-trending'));
    await tester.tap(trending);
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('thuraya-navigation-flight')),
      findsNothing,
    );

    await tester.pumpAndSettle();
    expect(
      tester.getCenter(
        find.byKey(const ValueKey('thuraya-navigation-selection')),
      ),
      tester.getCenter(trending),
    );
  });

  testWidgets('navigates between all implemented main tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    Text navigationLabel(String label) => tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('thuraya-bottom-navigation')),
        matching: find.text(label),
      ),
    );

    expect(navigationLabel('الرئيسية').style?.color, AppColors.light.primary);

    await tester.tap(find.byKey(const ValueKey('navigation-wheel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('wheel-page')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('login-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('navigation-choose-restaurant')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.byKey(const ValueKey('choose-restaurant-page')),
      findsOneWidget,
    );
    expect(navigationLabel('اختر لي').style?.color, AppColors.light.primary);

    await tester.tap(find.byKey(const ValueKey('navigation-trending')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('trending-page')), findsOneWidget);
    expect(navigationLabel('الترند').style?.color, AppColors.light.primary);

    await tester.tap(find.byKey(const ValueKey('navigation-account')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('account-page')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('login-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('trending-page')), findsOneWidget);
    expect(
      navigationLabel('حسابي').style?.color,
      AppColors.light.textSecondary,
    );

    await tester.tap(find.byKey(const ValueKey('navigation-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);
    expect(navigationLabel('الرئيسية').style?.color, AppColors.light.primary);
  });

  testWidgets('RTL reviews retain scroll position across tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(const ValueKey('home-page')));
    final restaurant = MockRestaurants.localized(
      AppLocalizations.of(context),
    ).first;
    Navigator.of(
      context,
    ).pushNamed(AppRouteNames.restaurantDetails, arguments: restaurant);
    await tester.pumpAndSettle();
    final reviewsTab = find.byKey(const ValueKey('restaurant-details-reviews'));
    await tester.ensureVisible(reviewsTab);
    await tester.tap(reviewsTab);
    await tester.pumpAndSettle();

    final reviewsTitle = find.text('التقييمات');
    expect(reviewsTitle, findsOneWidget);
    expect(Directionality.of(tester.element(reviewsTitle)), TextDirection.rtl);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-reviews-list')),
        matching: find.text('124 تقييمًا'),
      ),
      findsOneWidget,
    );
    expect(find.text('عبدالله محمد'), findsOneWidget);

    const longReview =
        'تجربة جميلة جداً، الخدمة ممتازة والطعام كان رائعاً. سأكرر الزيارة بالتأكيد.';
    expect(tester.getSize(find.text(longReview)).height, greaterThan(26));

    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-reviews-list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));

    await tester.scrollUntilVisible(
      find.text('فيصل القحطاني'),
      400,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('restaurant-reviews-list')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('فيصل القحطاني').hitTestable(), findsOneWidget);
    final reviewOffset = scrollable.position.pixels;

    final editorialTab = find.byKey(
      const ValueKey('restaurant-details-thuraya-tab'),
    );
    await tester.ensureVisible(editorialTab);
    await tester.pumpAndSettle();
    expect(editorialTab.hitTestable(), findsOneWidget);
    await tester.tap(editorialTab);
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);

    expect(
      find.byKey(const ValueKey('restaurant-details-page')),
      findsOneWidget,
    );
    await tester.ensureVisible(reviewsTab);
    await tester.pumpAndSettle();
    await tester.tap(reviewsTab);
    await tester.pumpAndSettle();
    final restoredReviews = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-reviews-list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(restoredReviews.position.pixels, closeTo(reviewOffset, 1));

    expect(
      find.byKey(const ValueKey('thuraya-bottom-navigation')),
      findsNothing,
    );
    final back = find.byKey(const ValueKey('restaurant-details-sticky-back'));
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(
      tester.element(find.byKey(const ValueKey('home-page'))),
      same(context),
    );
    expect(find.byKey(const ValueKey('home-map')), findsOneWidget);
  });

  testWidgets('shows the Arabic empty reviews state', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ThurayaApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(const ValueKey('home-page')));
    final source = MockRestaurants.localized(
      AppLocalizations.of(context),
    ).first;
    final restaurantWithoutReviews = Restaurant(
      id: source.id,
      cardImage: source.cardImage,
      coverImage: source.coverImage,
      name: source.name,
      category: source.category,
      neighborhood: source.neighborhood,
      priceLevel: source.priceLevel,
      rating: 0,
      reviewCount: 0,
      description: source.description,
      galleryImages: source.galleryImages,
      reviews: const [],
      cardStatus: source.cardStatus,
    );

    Navigator.of(context).pushNamed(
      AppRouteNames.restaurantReviews,
      arguments: restaurantWithoutReviews,
    );
    await tester.pumpAndSettle();

    final emptyState = find.text('لا توجد تقييمات حتى الآن');
    expect(emptyState, findsOneWidget);
    expect(Directionality.of(tester.element(emptyState)), TextDirection.rtl);
    expect(
      find.byKey(const ValueKey('restaurant-reviews-empty')),
      findsOneWidget,
    );
  });
}
