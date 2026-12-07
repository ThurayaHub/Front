import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/core/widgets/thuraya_result_reveal.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/choose_restaurant/models/choose_restaurant_dto.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_controller.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_page.dart';
import 'package:thuraya/features/choose_restaurant/services/choose_restaurant_service.dart';
import 'package:thuraya/features/choose_restaurant/services/restaurant_lookup_service.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

import '../../../fixtures/restaurant_details_fixture.dart';

void main() {
  testWidgets(
    'optional preferences are visible together and can all be skipped',
    (tester) async {
      final gateway = _ChooseGateway();
      await _open(tester, gateway);
      expect(find.byType(ThurayaBottomNavigationBar), findsOneWidget);
      expect(find.byKey(const ValueKey('choose-category-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('choose-price-2')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('choose-neighborhoods')),
        findsOneWidget,
      );
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(gateway.requests.single.toJson(), {
        'priceLevelIds': [],
        'categoryIds': [],
        'neighborhoodIds': [],
      });
      expect(find.byType(ThurayaResultReveal), findsOneWidget);
    },
  );

  testWidgets(
    'neighborhood search, multi-selection and choose again preserve all IDs',
    (tester) async {
      final gateway = _ChooseGateway();
      await _open(tester, gateway);
      await tester.tap(find.byKey(const ValueKey('choose-category-2')));
      await tester.tap(find.byKey(const ValueKey('choose-category-8')));
      await tester.tap(find.byKey(const ValueKey('choose-price-2')));
      final neighborhoods = find.byKey(const ValueKey('choose-neighborhoods'));
      await tester.ensureVisible(neighborhoods);
      await tester.tap(neighborhoods);
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('choose-neighborhood-search'));
      await tester.enterText(field, 'ملقا');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('choose-neighborhood-15')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('choose-neighborhood-16')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('choose-neighborhood-done')));
      await tester.pumpAndSettle();
      expect(find.text('Al Malqa'), findsOneWidget);
      await _submit(tester);
      await tester.pumpAndSettle();
      final again = find.byKey(const ValueKey('choose-again'));
      await tester.ensureVisible(again);
      await tester.tap(again);
      await tester.pumpAndSettle();
      expect(gateway.requests, hasLength(2));
      for (final request in gateway.requests) {
        expect(request.toJson(), {
          'priceLevelIds': [2],
          'categoryIds': [2, 8],
          'neighborhoodIds': [16],
        });
      }
      await tester.tap(find.byKey(const ValueKey('choose-result-close')));
      await tester.pumpAndSettle();
      expect(find.text('Al Malqa'), findsOneWidget);
      expect(find.byType(ThurayaResultReveal), findsNothing);
    },
  );

  for (final failure in [404, 500]) {
    testWidgets(
      'selection error $failure keeps preferences and skips the reveal',
      (tester) async {
        final gateway = _ChooseGateway()
          ..error = ApiException('Raw problem', statusCode: failure);
        final controller = await _open(tester, gateway);
        await tester.tap(find.byKey(const ValueKey('choose-category-8')));
        await _submit(tester);
        await tester.pumpAndSettle();
        final notice = find.byKey(
          ValueKey(failure == 404 ? 'choose-no-match' : 'choose-request-error'),
        );
        await tester.ensureVisible(notice);
        expect(notice, findsOneWidget);
        expect(find.byType(ThurayaResultReveal), findsNothing);
        expect(find.text('Raw problem'), findsNothing);
        expect(controller.selectedCategoryIds, {8});
        if (failure == 404) {
          final reset = find.text('Reset preferences');
          await tester.ensureVisible(reset);
          await tester.tap(reset);
          await tester.pumpAndSettle();
          expect(controller.selectedCategoryIds, isEmpty);
        }
        gateway.error = null;
        await _submit(tester);
        await tester.pumpAndSettle();
        expect(find.byType(ThurayaResultReveal), findsOneWidget);
        expect(
          gateway.requests.last.categoryIds,
          failure == 404 ? isEmpty : [8],
        );
      },
    );
  }

  for (final hasCategories in [true, false]) {
    testWidgets('result shows one Thuraya score, categories: $hasCategories', (
      tester,
    ) async {
      await _open(
        tester,
        _ChooseGateway(),
        detailsLoader: (_) async => RestaurantDetailsDto.fromJson({
          ...restaurantDetailsData,
          'id': _recommendation.id,
          if (hasCategories) 'editorial': {'ratings': categoryRatingsData},
        }),
      );
      await _submit(tester);
      await tester.pumpAndSettle();

      expect(
        find.text('3.8 out of 5'),
        hasCategories ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('9.5 out of 10'),
        hasCategories ? findsNothing : findsOneWidget,
      );
      expect(find.text('4.7 out of 5'), findsNothing);
    });
  }

  for (final locale in ['ar', 'en']) {
    testWidgets(
      '$locale result appears after selection without waiting for optional details',
      (tester) async {
        final selection = Completer<ChooseRestaurantResponseDto>();
        final details = Completer<RestaurantDetailsDto>();
        final gateway = _ChooseGateway(selection);
        RouteSettings? route;
        await _open(
          tester,
          gateway,
          locale: locale,
          disableAnimations: locale == 'ar',
          size: locale == 'ar' ? const Size(320, 580) : const Size(430, 932),
          detailsLoader: (_) => details.future,
          onRoute: (settings) => route = settings,
        );
        await _submit(tester);
        await _submit(tester);
        expect(gateway.requests, hasLength(1));
        expect(find.byType(ThurayaResultReveal), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        selection.complete(_recommendation);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        final entrance = tester.widget<FadeTransition>(
          find.byKey(const ValueKey('thuraya-result-entrance')),
        );
        expect(entrance.opacity.value, locale == 'ar' ? 1 : 0);
        await tester.pumpAndSettle();
        final name = find.text(
          locale == 'ar' ? 'ساكورا الرياض' : 'Riyadh Sakura',
        );
        expect(name, findsOneWidget);
        expect(
          Directionality.of(tester.element(name)),
          locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(find.byType(ThurayaStarBadge), findsOneWidget);
        expect(
          find.byKey(const ValueKey('choose-photo-fallback')),
          findsOneWidget,
        );
        final view = find.byKey(const ValueKey('choose-view-restaurant'));
        await tester.ensureVisible(view);
        await tester.tap(view);
        await tester.pumpAndSettle();
        expect(route?.name, AppRouteNames.restaurantDetailsFor(1));
        expect(route?.arguments, 1);
        Navigator.of(tester.element(find.text('Restaurant details'))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(ThurayaResultReveal), findsOneWidget);
        details.completeError(Exception('Unavailable'));
        await tester.pumpAndSettle();
        expect(name, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<ChooseRestaurantController> _open(
  WidgetTester tester,
  _ChooseGateway gateway, {
  String locale = 'en',
  bool disableAnimations = false,
  Size size = const Size(390, 844),
  RestaurantDetailsLoader? detailsLoader,
  ValueChanged<RouteSettings>? onRoute,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = ChooseRestaurantController(
    lookupGateway: _LookupGateway(),
    chooseGateway: gateway,
    detailsLoader:
        detailsLoader ?? (_) => Future.error(Exception('No details')),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _TestApp(
      controller: controller,
      locale: Locale(locale),
      disableAnimations: disableAnimations,
      onRoute: onRoute,
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('choose-submit')));
  await tester.pump();
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.controller,
    this.locale = const Locale('ar'),
    this.disableAnimations = false,
    this.onRoute,
  });
  final ChooseRestaurantController controller;
  final Locale locale;
  final bool disableAnimations;
  final ValueChanged<RouteSettings>? onRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      onGenerateRoute: (settings) {
        onRoute?.call(settings);
        return MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Restaurant details')),
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChooseRestaurantPage(controller: controller),
    );
  }
}

class _LookupGateway implements RestaurantLookupGateway {
  @override
  Future<List<RestaurantLookupItemDto>> getPriceLevels() async => const [
    RestaurantLookupItemDto(id: 1, name: 'Cheap', description: null),
    RestaurantLookupItemDto(id: 2, name: 'Medium', description: null),
  ];

  @override
  Future<List<RestaurantLookupItemDto>> getCategories() async => const [
    RestaurantLookupItemDto(id: 2, name: 'Asian', description: null),
    RestaurantLookupItemDto(id: 8, name: 'Japanese', description: null),
  ];

  @override
  Future<List<NeighborhoodLookupDto>> getNeighborhoods() async => const [
    NeighborhoodLookupDto(
      id: 15,
      nameAr: 'العليا',
      nameEn: 'Al Olaya',
      cityAr: 'الرياض',
      cityEn: 'Riyadh',
      countryCode: 'SA',
    ),
    NeighborhoodLookupDto(
      id: 16,
      nameAr: 'الملقا',
      nameEn: 'Al Malqa',
      cityAr: 'الرياض',
      cityEn: 'Riyadh',
      countryCode: 'SA',
    ),
  ];
}

class _ChooseGateway implements ChooseRestaurantGateway {
  _ChooseGateway([this.pendingRecommendation]);

  Completer<ChooseRestaurantResponseDto>? pendingRecommendation;
  Object? error;
  final requests = <ChooseRestaurantRequest>[];

  @override
  Future<ChooseRestaurantResponseDto> choose(
    ChooseRestaurantRequest request,
  ) async {
    requests.add(request);
    if (error case final failure?) throw failure;
    final pending = pendingRecommendation;
    if (pending != null) return pending.future;
    return _recommendation;
  }
}

const _recommendation = ChooseRestaurantResponseDto(
  id: 1,
  name: 'Riyadh Sakura',
  nameArabic: 'ساكورا الرياض',
  description: 'A modern Japanese restaurant.',
  descriptionArabic: 'مطعم ياباني عصري.',
  address: 'Riyadh',
  latitude: 24.7,
  longitude: 46.6,
  googleMapsUrl: 'https://maps.example/1',
  priceLevelId: 2,
  priceLevelName: 'Medium',
  neighborhoodId: 16,
  neighborhoodNameAr: 'الملقا',
  neighborhoodNameEn: 'Al Malqa',
  userRatingAverage: 4.5,
  reviewCount: 8,
  mainPhotoUrl: null,
  hasThurayaStar: true,
  categories: [RestaurantCategoryDto(id: 8, name: 'Japanese')],
);
