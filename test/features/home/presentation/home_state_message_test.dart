import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/services/restaurant_lookup_service.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/models/supported_map_region.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/home_controls.dart';
import 'package:thuraya/features/home/services/restaurant_map_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('a map failure while browsing names the map, then retries', (
    tester,
  ) async {
    final gateway = _Gateway(fail: true);
    final controller = RestaurantSearchController(
      searchGateway: gateway,
      lookupGateway: const _Lookups(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);
    expect(controller.hasSearchError, isTrue);

    await tester.pumpWidget(_testApp(controller));
    await tester.pump();

    // Browsing is not a search, so the card is about the map's restaurants.
    expect(find.text('تعذر تحميل المطاعم على الخريطة حالياً'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.cloud_off_outlined));
    expect(icon.color, AppColors.light.error);

    final calls = gateway.calls;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    expect(gateway.calls, greaterThan(calls));

    // In search, the same failure is about the search results.
    gateway.fail = true;
    await controller.loadViewport(_viewport);
    controller.isDiscovering = true;
    await tester.pumpWidget(_testApp(controller, key: UniqueKey()));
    await tester.pump();
    expect(
      find.text('تعذّر تحميل نتائج البحث. حاول مرة أخرى.'),
      findsOneWidget,
    );
  });

  testWidgets('an empty map uses the same words as the list', (tester) async {
    final controller = RestaurantSearchController(
      searchGateway: _Gateway(),
      lookupGateway: const _Lookups(),
    );
    addTearDown(controller.dispose);
    await controller.loadViewport(_viewport);

    await tester.pumpWidget(_testApp(controller));
    await tester.pump();

    expect(find.text('لا توجد مطاعم تطابق بحثك.'), findsOneWidget);
    expect(find.text('جرّب تغيير البحث أو إزالة بعض الفلاتر'), findsOneWidget);
    // The colloquial title is no longer used.
    expect(find.text('ما لقينا مطاعم تطابق بحثك'), findsNothing);
    final icon = tester.widget<Icon>(find.byIcon(Icons.search_off_rounded));
    expect(icon.color, AppColors.light.primary);
  });
}

Widget _testApp(RestaurantSearchController controller, {Key? key}) =>
    MaterialApp(
      key: key,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SizedBox(
          width: 375,
          height: 700,
          child: Stack(
            children: [
              HomeResultsFeedback(controller: controller, onClear: () {}),
            ],
          ),
        ),
      ),
    );

const _viewport = SupportedMapBounds(
  southwestLatitude: 24.6,
  southwestLongitude: 46.5,
  northeastLatitude: 24.8,
  northeastLongitude: 46.8,
);

class _Gateway implements RestaurantSearchGateway {
  _Gateway({this.fail = false});

  bool fail;
  int calls = 0;

  @override
  Future<List<RestaurantMapMarker>> loadViewport(
    RestaurantSearchFilters filters,
    SupportedMapBounds bounds, {
    required SupportedMapBounds cacheExtent,
    required bool includeListMetadata,
  }) async {
    calls++;
    if (fail) throw StateError('Offline');
    return const [];
  }
}

class _Lookups implements RestaurantLookupGateway {
  const _Lookups();

  @override
  Future<List<RestaurantLookupItemDto>> getCategories() async => const [];

  @override
  Future<List<NeighborhoodLookupDto>> getNeighborhoods() async => const [];

  @override
  Future<List<RestaurantLookupItemDto>> getPriceLevels() async => const [];
}
