import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_search_result_card.dart';
import 'package:thuraya/features/restaurant_details/models/branch.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('one facts line skips the district already in the name', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _testApp(
        RestaurantSearchResultCard(
          restaurant: _marker(),
          distance: '2.1 كم',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('جمر وسدو · الربيع'), findsOneWidget);
    // "حي الربيع" repeats the branch in the name, so it is left out.
    expect(find.text('سعودي · 2.1 كم · \u2066\$\$\$\u2069'), findsOneWidget);
    expect(find.textContaining('حي الربيع'), findsNothing);
    // No disclosure chevron; the whole card is the tap target.
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    await tester.tap(find.byKey(const ValueKey('restaurant-result-7')));
    expect(taps, 1);
  });

  testWidgets('the Star sits on the photo and the community star is gold', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(RestaurantSearchResultCard(restaurant: _marker(), onTap: () {})),
    );
    await tester.pump();

    final card = tester.getRect(
      find.byKey(const ValueKey('restaurant-result-7')),
    );
    final award = tester.getRect(
      find.byKey(const ValueKey('restaurant-result-thuraya-star-7')),
    );
    // RTL: the photo is on the right, so the Star is in the card's right
    // quarter, not beside the name.
    expect(award.center.dx, greaterThan(card.right - card.width / 4));
    final star = tester.widget<Icon>(find.byIcon(Icons.star_rounded));
    expect(star.color, AppColors.light.ratingAccent);
  });

  testWidgets('a different district is kept, and "Other" names the place', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        RestaurantSearchResultCard(
          restaurant: _marker(
            category: 'Other',
            placeType: RestaurantMapPlaceType.cafe,
            neighborhood: 'حي العليا',
            star: false,
          ),
          onTap: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('مقهى · حي العليا · \u2066\$\$\$\u2069'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('restaurant-result-thuraya-star-7')),
      findsNothing,
    );
  });
}

RestaurantMapMarker _marker({
  String category = 'Saudi',
  RestaurantMapPlaceType placeType = RestaurantMapPlaceType.restaurant,
  String neighborhood = 'حي الربيع',
  bool star = true,
}) => RestaurantMapMarker(
  id: 3,
  branch: const BranchLabel(id: 7, name: 'Al Rabie', nameArabic: 'الربيع'),
  name: 'Ember & Loom',
  nameArabic: 'جمر وسدو',
  latitude: 24.8,
  longitude: 46.6,
  placeType: placeType,
  priceLevelId: 3,
  hasThurayaStar: star,
  userRatingAverage: 4,
  reviewCount: 18,
  primaryCategoryName: category,
  neighborhoodNameAr: neighborhood,
);

Widget _testApp(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(
    body: Center(child: SizedBox(width: 375, child: child)),
  ),
);
