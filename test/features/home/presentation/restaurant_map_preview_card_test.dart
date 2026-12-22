import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_map_preview_card.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

import '../../../fixtures/restaurant_details_fixture.dart';

void main() {
  testWidgets('shows API image, RTL content, and both real rating types', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(_card(_details)));
    await tester.pump();

    expect(find.text('مائدة الرياض'), findsOneWidget);
    // Facts replace the description, and the community star uses the
    // rating color.
    expect(find.text('مطعم سعودي عصري.'), findsNothing);
    expect(find.text('سعودي · \u2066\$\$\$\u2069'), findsOneWidget);
    final star = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-preview-user-rating')),
        matching: find.byIcon(Icons.star_rounded),
      ),
    );
    expect(star.color, AppColors.light.ratingAccent);
    // One primary action, and the Star sits on the photo.
    expect(
      find.byKey(const ValueKey('restaurant-preview-details')),
      findsOneWidget,
    );
    final photo = tester.getRect(
      find.byKey(const ValueKey('restaurant-preview-image')),
    );
    final award = tester.getRect(
      find.byKey(const ValueKey('restaurant-preview-thuraya-star-42')),
    );
    expect(photo.contains(award.center), isTrue);
    expect(
      find.byKey(const ValueKey('restaurant-preview-image')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-preview-thuraya-rating')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-preview-user-rating')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-preview-thuraya-star-42')),
      findsOneWidget,
    );
    expect(find.text('4.7'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(8)'), findsOneWidget);
    expect(find.text('5 د'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('names the place type when the cuisine is "Other"', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'categories': [
        {'id': 1, 'name': 'Other'},
      ],
    });
    await tester.pumpWidget(
      _testApp(
        RestaurantMapPreviewCard(
          restaurant: details,
          placeType: RestaurantMapPlaceType.cafe,
          isFavorite: false,
          isUpdatingFavorite: false,
          onTap: () {},
          onFavoriteTap: () {},
          onClose: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('مقهى · \u2066\$\$\$\u2069'), findsOneWidget);
    expect(find.textContaining('أخرى'), findsNothing);
  });

  testWidgets('shows the category average instead of the older score', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'editorial': {'ratings': categoryRatingsData},
    });
    await tester.pumpWidget(_testApp(_card(details)));
    await tester.pump();

    expect(find.text('3.8'), findsOneWidget);
    expect(find.text('4.7'), findsNothing);
  });

  testWidgets('hides unavailable ratings and uses the Thuraya fallback image', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(_card(_detailsWithoutRatings)));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('restaurant-preview-image-fallback')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-preview-thuraya-rating')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('restaurant-preview-user-rating')),
      findsNothing,
    );
    expect(find.byType(Divider), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('0.0'), findsNothing);
    expect(find.text('(0)'), findsNothing);
  });

  testWidgets('favorite action does not trigger details navigation', (
    tester,
  ) async {
    var openCount = 0;
    var favoriteCount = 0;
    await tester.pumpWidget(
      _testApp(
        RestaurantMapPreviewCard(
          restaurant: _details,
          isFavorite: false,
          isUpdatingFavorite: false,
          onTap: () => openCount++,
          onFavoriteTap: () => favoriteCount++,
          onClose: () {},
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('restaurant-preview-favorite')));
    await tester.pump();

    expect(favoriteCount, 1);
    expect(openCount, 0);

    await tester.tap(find.byKey(const ValueKey('restaurant-preview-card')));
    await tester.pump();
    expect(openCount, 1);

    await tester.tap(find.byKey(const ValueKey('restaurant-preview-details')));
    await tester.pump();
    expect(openCount, 2);
    expect(favoriteCount, 1);
  });

  testWidgets('swiping down closes the sheet and swiping up opens details', (
    tester,
  ) async {
    var openCount = 0;
    var closeCount = 0;
    await tester.pumpWidget(
      _testApp(
        RestaurantMapPreviewCard(
          restaurant: _details,
          isFavorite: false,
          isUpdatingFavorite: false,
          onTap: () => openCount++,
          onFavoriteTap: () {},
          onClose: () => closeCount++,
        ),
      ),
    );
    final sheet = find.byKey(const ValueKey('restaurant-preview-card'));

    // A short drag springs back without doing anything.
    await tester.drag(sheet, const Offset(0, 20));
    await tester.pumpAndSettle();
    expect((closeCount, openCount), (0, 0));

    await tester.fling(sheet, const Offset(0, 160), 900);
    await tester.pumpAndSettle();
    expect(closeCount, 1);

    await tester.fling(sheet, const Offset(0, -120), 900);
    await tester.pumpAndSettle();
    expect(openCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('close action remains independent from card navigation', (
    tester,
  ) async {
    var openCount = 0;
    var closeCount = 0;
    await tester.pumpWidget(
      _testApp(
        RestaurantMapPreviewCard(
          restaurant: _details,
          isFavorite: true,
          isUpdatingFavorite: false,
          onTap: () => openCount++,
          onFavoriteTap: () {},
          onClose: () => closeCount++,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('restaurant-preview-close')));
    await tester.pump();

    expect(closeCount, 1);
    expect(openCount, 0);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });
}

final RestaurantDetailsDto _details = RestaurantDetailsDto.fromJson(
  restaurantDetailsData,
);

final RestaurantDetailsDto _detailsWithoutRatings =
    RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'photos': <Object>[],
      'reviewSummary': {
        ...(restaurantDetailsData['reviewSummary']! as Map<String, dynamic>),
        'userRatingAverage': null,
        'reviewCount': 0,
        'adminRatingAverage': null,
        'adminRatingCount': 0,
      },
      'adminRatings': <Object>[],
      'isFavorite': false,
    });

RestaurantMapPreviewCard _card(RestaurantDetailsDto details) {
  return RestaurantMapPreviewCard(
    restaurant: details,
    isFavorite: details.isFavorite,
    isUpdatingFavorite: false,
    onTap: () {},
    onFavoriteTap: () {},
    onClose: () {},
  );
}

Widget _testApp(Widget child) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      body: Center(child: SizedBox(width: 390, child: child)),
    ),
  );
}
