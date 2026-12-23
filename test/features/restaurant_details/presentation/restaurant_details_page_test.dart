import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/auth_service.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/auth/auth_session_store.dart';
import 'package:thuraya/core/auth/models/auth_models.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/presentation/restaurant_details_page.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_external_actions.dart';
import 'package:thuraya/features/restaurant_reviews/services/restaurant_review_service.dart';
import 'package:thuraya/features/restaurant_reviews/models/restaurant_reviews_data.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/restaurant_reviews_page.dart';
import 'package:thuraya/features/restaurants/models/restaurant_review.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

import '../../../fixtures/restaurant_details_fixture.dart';

void main() {
  for (final arabic in [true, false]) {
    testWidgets(
      'branch selector updates the visit and keeps the parent (Arabic $arabic)',
      (tester) async {
        tester.view.physicalSize = Size(arabic ? 360 : 460, 960);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const labels = [
          {'id': 10, 'name': 'Al-Rabie', 'nameArabic': 'الربيع'},
          {
            'id': 20,
            'name': 'Al-Murooj',
            'nameArabic': 'المروج',
            'address': 'North Road',
            'addressArabic': 'طريق الشمال',
            'latitude': 24.7,
            'longitude': 46.7,
          },
        ];
        RestaurantDetailsDto location(int index) =>
            RestaurantDetailsDto.fromJson({
              ...restaurantDetailsData,
              'branch': labels[index],
              'branches': labels,
              'visitedBranch': labels.first,
              'address': labels[index]['address'] ?? 'Street $index',
            });
        final service = _TestRestaurantDetailsService(
          (id) async => location(1),
        );
        await tester.pumpWidget(
          _testPreloadedApp(
            details: location(0),
            detailsService: service,
            language: arabic ? 'ar' : 'en',
            dark: arabic,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            arabic
                ? 'تمت زيارة هذا الفرع من ثريا'
                : 'Thuraya visited this branch.',
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        final selector = find.byKey(const ValueKey('branch-current'));
        await tester.ensureVisible(selector);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        expect(
          find.textContaining(arabic ? 'طريق الشمال' : 'North Road'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('branch-option-20')));
        await tester.pumpAndSettle();
        expect(
          find.text(arabic ? 'طريق الشمال' : 'North Road'),
          findsOneWidget,
        );
        expect(find.text('Street 0'), findsNothing);
        expect(
          find.text(
            arabic
                ? 'تمت مراجعة هذا المطعم من ثريا في فرع الربيع'
                : 'Thuraya reviewed this restaurant at the Al-Rabie branch.',
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('late reviews cannot replace a new branch and its selected tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(460, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const choices = [
      {'id': 10, 'name': 'North'},
      {'id': 20, 'name': 'South'},
    ];
    RestaurantDetailsDto details(int index) => RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'branch': choices[index],
      'branches': choices,
    });
    final reviews = _DelayedReviewService();
    await tester.pumpWidget(
      _testPreloadedApp(
        details: details(0),
        language: 'en',
        detailsService: _TestRestaurantDetailsService((_) async => details(1)),
        reviewService: reviews,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('restaurant-details-reviews')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(reviews.branches, [10]);
    await tester.tap(find.byKey(const ValueKey('branch-current')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('branch-option-20')));
    await tester.pumpAndSettle();
    expect(reviews.branches, [10, 20]);
    reviews.firstRequest.completeError(
      const ApiException('Late failure at North'),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('restaurant-reviews-empty')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-reviews-error')),
      findsNothing,
    );
    expect(find.text('South'), findsOneWidget);
  });

  for (final phone in ['+966110000007', '  ']) {
    testWidgets('Call shows only with a branch phone (${phone.trim()})', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testPreloadedApp(
          language: 'en',
          details: RestaurantDetailsDto.fromJson({
            ...restaurantDetailsData,
            'branch': {'id': 1, 'phone': phone},
            'branches': [
              {'id': 1},
            ],
          }),
        ),
      );
      await tester.pumpAndSettle();
      // Stand in for the phone app; it refuses, so the error shows.
      final launched = <Object?>[];
      const launcher = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(launcher, (call) async {
        launched.add((call.arguments as Map)['url']);
        return false;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
      final call = find.byKey(const ValueKey('restaurant-details-call'));
      if (phone.trim().isEmpty) {
        expect(call, findsNothing);
        return;
      }
      expect(
        find.descendant(of: call, matching: find.text('Call')),
        findsOneWidget,
      );
      // Side by side, sharing one height.
      final review = find.byKey(const ValueKey('restaurant-write-review'));
      expect(tester.getSize(call).height, tester.getSize(review).height);
      expect(tester.getTopLeft(call).dy, tester.getTopLeft(review).dy);
      await tester.tap(call);
      await tester.pumpAndSettle();
      expect(launched, ['tel:+966110000007']);
      expect(find.text('Unable to open this contact method.'), findsOneWidget);
    });
  }

  testWidgets('header actions stack when large text would break a label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _testPreloadedApp(
        details: RestaurantDetailsDto.fromJson({
          ...restaurantDetailsData,
          'branch': {'id': 1, 'phone': '+966110000007'},
          'branches': [
            {'id': 1},
          ],
        }),
      ),
    );
    await tester.pumpAndSettle();
    final call = find.byKey(const ValueKey('restaurant-details-call'));
    final review = find.byKey(const ValueKey('restaurant-write-review'));
    // One above the other, each the full content width.
    expect(
      tester.getTopLeft(review).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(call).dy),
    );
    expect(tester.getSize(call).width, tester.getSize(review).width);
    expect(tester.getSize(call).width, greaterThan(300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('single location has no branch picker', (tester) async {
    await tester.pumpWidget(
      _testPreloadedApp(
        details: RestaurantDetailsDto.fromJson({
          ...restaurantDetailsData,
          'branch': {'id': 1},
          'branches': [
            {'id': 1},
          ],
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('branch-current')), findsNothing);
  });

  testWidgets('preloaded map details open without a duplicate API load', (
    tester,
  ) async {
    await tester.pumpWidget(_testPreloadedApp());
    await tester.pump();

    expect(
      find.byKey(const ValueKey('restaurant-details-page')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-details-loading')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('restaurant-details-thuraya-star')),
      findsOneWidget,
    );
    expect(find.text('مائدة الرياض'), findsOneWidget);
    expect(find.text('الحالة'), findsNothing);
    expect(find.text('Published'), findsNothing);
  });

  testWidgets('shows localized editorial dishes, scores and a safe menu', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'editorial': {
        'overviewArabic': 'وصف تحريري',
        'ratings': {
          'taste': 4.2,
          'foodQualityForPrice': 3.5,
          'atmosphere': 4,
          'service': 5,
        },
        'dishes': [
          {
            'name': 'Jareesh',
            'nameArabic': 'جريش',
            'commentArabic': 'طبق مميز',
          },
        ],
        'menuUrl': 'https://example.com/menu',
        'menuPhotos': [
          {
            'url': 'assets/images/restaurant_details/cover.png',
            'source': 'menu',
            'caption': 'Page 1',
          },
          {
            'url': 'assets/images/restaurant_details/gallery_food.jpeg',
            'source': 'menu',
            'caption': 'Page 2',
          },
        ],
      },
    });
    final actions = _TestExternalActions();
    await tester.pumpWidget(
      _testPreloadedApp(details: details, externalActions: actions),
    );
    await _openTab(tester, 'restaurant-details-thuraya-tab');
    expect(find.text('وصف تحريري'), findsOneWidget);
    expect(find.text('وش جربنا؟'), findsOneWidget);
    expect(find.text('جريش'), findsOneWidget);
    expect(find.text('تقييم ثريا'), findsOneWidget);
    // Rows show the value only; "out of 5" is said once and read out.
    expect(find.textContaining('/ 5'), findsNothing);
    expect(find.text('3.5'), findsOneWidget);
    expect(find.bySemanticsLabel('الطعم'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('الطعم')).value,
      '4.2 من ٥',
    );
    // (4.2 + 3.5 + 4 + 5) / 4
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-details-thuraya-average')),
        matching: find.text('4.2'),
      ),
      findsOneWidget,
    );

    await _openTab(tester, 'restaurant-details-menu-tab');
    final menu = find.byKey(const ValueKey('restaurant-menu-link'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    expect(actions.menuUri, Uri.parse('https://example.com/menu'));
    final image = find.byKey(const ValueKey('restaurant-menu-image-0'));
    await tester.ensureVisible(image);
    await tester.tap(image);
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    await tester.tap(find.byTooltip('الصورة التالية'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
  });

  testWidgets(
    'prioritizes official photos and keeps unsafe menu links hidden',
    (tester) async {
      final details = RestaurantDetailsDto.fromJson({
        ...restaurantDetailsData,
        'photos': [
          {
            'id': 1,
            'url': 'assets/images/restaurant_details/cover.png',
            'displayOrder': 1,
            'isCoverPhoto': true,
            'source': 'legacy',
          },
        ],
        'editorial': {
          'menuUrl': 'javascript:alert(1)',
          'dishes': [
            {
              'name': 'Dish',
              'photos': [
                {
                  'url': 'assets/images/restaurant_details/gallery_food.jpeg',
                  'source': 'thuraya',
                },
              ],
            },
          ],
        },
        'communityPhotos': [
          {
            'url': 'assets/images/restaurant_details/gallery_dining.jpeg',
            'source': 'community',
          },
        ],
      });
      await tester.pumpWidget(_testPreloadedApp(details: details));
      await tester.pumpAndSettle();
      final previews = <Image>[];
      for (var index = 0; index < 3; index++) {
        await _showHeroPage(tester, index);
        previews.add(
          tester.widget<Image>(
            find.descendant(
              of: find.byKey(ValueKey('restaurant-details-preview-$index')),
              matching: find.byType(Image),
            ),
          ),
        );
      }
      expect(
        (previews.first.image as AssetImage).assetName,
        endsWith('gallery_food.jpeg'),
      );
      expect(previews.map((image) => image.alignment), [
        Alignment.bottomRight,
        Alignment.center,
        Alignment.center,
      ]);
      await _openTab(tester, 'restaurant-details-menu-tab');
      expect(find.byKey(const ValueKey('restaurant-menu-link')), findsNothing);
      expect(
        find.byKey(const ValueKey('restaurant-menu-empty')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'uses the designated cover and opens the sorted, swipeable gallery',
    (tester) async {
      final details = RestaurantDetailsDto.fromJson({
        ...restaurantDetailsData,
        'photos': [
          {
            'id': 1,
            'url': 'assets/images/restaurant_details/cover.png',
            'caption': 'Hero',
            'displayOrder': 3,
            'isCoverPhoto': true,
          },
          {
            'id': 2,
            'url': 'assets/images/restaurant_details/gallery_food.jpeg',
            'caption': 'Food',
            'displayOrder': 2,
            'isCoverPhoto': false,
          },
          {
            'id': 3,
            'url': 'assets/images/restaurant_details/gallery_dining.jpeg',
            'caption': 'Dining',
            'displayOrder': 1,
            'isCoverPhoto': false,
          },
        ],
      });

      await tester.pumpWidget(_testPreloadedApp(details: details));
      await tester.pump();

      final hero = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const ValueKey('restaurant-details-preview-0')),
          matching: find.byType(Image),
        ),
      );
      expect(
        (hero.image as AssetImage).assetName,
        'assets/images/restaurant_details/cover.png',
      );
      expect(
        find.byKey(const ValueKey('restaurant-gallery-image-0')),
        findsNothing,
      );
      final viewAll = find.byKey(
        const ValueKey('restaurant-details-view-all-photos'),
      );
      await tester.ensureVisible(viewAll);
      await tester.tap(viewAll);
      await tester.pumpAndSettle();
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 3);
      expect(
        find.byKey(const ValueKey('restaurant-photo-cover')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('restaurant-gallery-image-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('restaurant-gallery-image-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('restaurant-gallery-image-2')),
        findsNothing,
      );
      final tile = find.byKey(const ValueKey('restaurant-gallery-image-0'));
      await _scrollPhotosTo(tester, tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('restaurant-photo-viewer')),
        findsOneWidget,
      );
      expect(find.text('Dining'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsWidgets);
      await tester.tap(find.byTooltip('الصورة التالية'));
      await tester.pumpAndSettle();
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);

      final viewer = find.byKey(const ValueKey('restaurant-photo-viewer'));
      final page = find.descendant(of: viewer, matching: find.byType(PageView));
      // A short drag follows the finger, then settles on the same photo.
      await tester.drag(page, const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);
      await tester.drag(page, const Offset(-420, 0));
      await tester.pumpAndSettle();
      expect(find.text('Dining'), findsOneWidget);
      expect(
        tester.widget<PageView>(page).controller!.page,
        moreOrLessEquals(1),
      );

      final center = tester.getCenter(page);
      final top = await tester.startGesture(center.translate(0, -36));
      final bottom = await tester.startGesture(center.translate(0, 36));
      await top.moveBy(const Offset(0, -60));
      await bottom.moveBy(const Offset(0, 60));
      await top.up();
      await bottom.up();
      await tester.pumpAndSettle();
      final photos = tester.widgetList<InteractiveViewer>(
        find.descendant(of: viewer, matching: find.byType(InteractiveViewer)),
      );
      expect(
        photos.any(
          (photo) =>
              photo.transformationController!.value.getMaxScaleOnAxis() > 1,
        ),
        isTrue,
      );
    },
  );

  testWidgets('hides absent ratings and removes the Call action', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'reviewSummary': {
        'userRatingAverage': null,
        'reviewCount': 0,
        'adminRatingAverage': null,
        'adminRatingCount': 0,
      },
      'adminRatings': <Object>[],
      'thurayaReviewSummary': {
        'averageRating': null,
        'totalReviews': 0,
        'latestReview': null,
        'history': <Object>[],
      },
      'hasThurayaStar': false,
      // A general description is not a Thuraya review.
      'editorial': {'overviewArabic': 'مطعم في قلب الرياض.'},
    });

    await tester.pumpWidget(_testPreloadedApp(details: details));
    await tester.pump();

    expect(find.text('مطعم في قلب الرياض.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('restaurant-details-thuraya-rating')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('restaurant-details-reviews')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('restaurant-details-thuraya-star')),
      findsNothing,
    );
    expect(find.text('اتصال'), findsNothing);
    expect(find.text('الاتجاهات'), findsOneWidget);
    expect(find.byTooltip('مشاركة'), findsOneWidget);
    await _openTab(tester, 'restaurant-details-thuraya-tab');
    expect(find.text('لم تقيّم ثريا هذا المطعم بعد.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('restaurant-details-editorial-award')),
      findsNothing,
    );
  });

  for (final language in ['ar', 'en']) {
    testWidgets('keeps category ratings without past reviews ($language)', (
      tester,
    ) async {
      final details = RestaurantDetailsDto.fromJson({
        ...restaurantDetailsData,
        'editorial': {'ratings': categoryRatingsData},
      });
      await tester.pumpWidget(
        _testPreloadedApp(
          details: details,
          language: language,
          dark: language == 'en',
        ),
      );
      await _openTab(tester, 'restaurant-details-thuraya-tab');

      expect(
        find.byKey(const ValueKey('restaurant-details-thuraya-average')),
        findsOneWidget,
      );
      expect(
        find.text(language == 'ar' ? 'الخدمة' : 'Service'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('restaurant-details-editorial-award')),
        findsOneWidget,
      );
      for (final text in [
        'Past Thuraya reviews',
        'مراجعات ثريا السابقة',
        'Excellent.',
        'Excellent service and carefully prepared dishes.',
        '9.5',
        '4.7',
        '4.4',
      ]) {
        expect(
          find.text(text, skipOffstage: false),
          findsNothing,
          reason: text,
        );
      }
      expect(find.textContaining('Rated on'), findsNothing);
      expect(find.textContaining('تم التقييم في'), findsNothing);
    });
  }

  testWidgets('old review data alone does not render an editorial', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'hasThurayaStar': false,
    });
    await tester.pumpWidget(_testPreloadedApp(details: details));
    await _openTab(tester, 'restaurant-details-thuraya-tab');

    expect(
      find.byKey(const ValueKey('restaurant-details-not-reviewed')),
      findsOneWidget,
    );
    expect(find.text('Excellent.'), findsNothing);
    expect(
      find.text('Excellent service and carefully prepared dishes.'),
      findsNothing,
    );
  });

  testWidgets('Directions and Share receive the real details DTO', (
    tester,
  ) async {
    final actions = _TestExternalActions();
    await tester.pumpWidget(_testPreloadedApp(externalActions: actions));
    await tester.pump();

    final directions = find.byKey(
      const ValueKey('restaurant-details-directions'),
    );
    final share = find.byKey(const ValueKey('restaurant-details-share'));
    await tester.tap(share);
    await tester.pump();
    await tester.ensureVisible(directions);
    await tester.tap(directions);
    await tester.pump();

    expect(actions.directionsRestaurantId, 42);
    expect(actions.sharedRestaurantId, 42);
  });

  testWidgets('real review summary opens the API-backed review list', (
    tester,
  ) async {
    final reviewService = _ReviewListService([
      RestaurantReview(
        id: 1,
        restaurantId: 42,
        reviewerName: 'محمد',
        stars: 5,
        comment: 'ممتاز',
        createdAtUtc: DateTime.utc(2026, 9, 12),
      ),
    ]);
    await tester.pumpWidget(_testPreloadedApp(reviewService: reviewService));
    await tester.pump();

    final reviewsTile = find.byKey(
      const ValueKey('restaurant-details-reviews'),
    );
    await tester.ensureVisible(reviewsTile);
    await tester.tap(reviewsTile);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('review-card-1')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-reviews-list')),
        matching: find.text('8 تقييمات'),
      ),
      findsOneWidget,
    );
    expect(reviewService.requests, [42]);
    expect(
      find.byKey(const ValueKey('restaurant-rating-breakdown')),
      findsNothing,
    );
  });

  testWidgets('builds the rating breakdown from all published reviews', (
    tester,
  ) async {
    final details = RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'reviewSummary': {
        'userRatingAverage': 4.7,
        'reviewCount': 3,
        'adminRatingAverage': null,
        'adminRatingCount': 0,
      },
    });
    final reviews = _ReviewListService([
      for (final (index, stars) in [5, 4, 5].indexed)
        RestaurantReview(
          id: index + 1,
          restaurantId: 42,
          reviewerName: 'Reviewer',
          stars: stars,
          comment: null,
          createdAtUtc: DateTime.utc(2026, 9, 12),
        ),
    ]);
    await tester.pumpWidget(
      _testPreloadedApp(details: details, reviewService: reviews),
    );
    await tester.pump();
    await _openTab(tester, 'restaurant-details-reviews');

    final chart = find.byKey(const ValueKey('restaurant-rating-breakdown'));
    final bars = tester.widgetList<LinearProgressIndicator>(
      find.descendant(
        of: chart,
        matching: find.byType(LinearProgressIndicator),
      ),
    );
    expect(bars.map((bar) => bar.value), [2 / 3, 1 / 3, 0, 0, 0]);
  });

  testWidgets(
    'logged-out Favorite logs in then completes the API action once',
    (tester) async {
      final authController = _authController();
      final service = _FavoriteDetailsService();
      await tester.pumpWidget(
        _testPreloadedApp(
          authController: authController,
          detailsService: service,
        ),
      );
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey('restaurant-details-favorite')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
      expect(service.favoriteTargets, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('login-phone')),
        '0500000000',
      );
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
      await tester.tap(find.byKey(const ValueKey('otp-submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('login-page')), findsNothing);
      expect(service.detailsRequests, 1);
      expect(service.favoriteTargets, [true]);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'logged-out review logs in, submits once, and refreshes details',
    (tester) async {
      final authController = _authController();
      final detailsService = _ReviewDetailsService();
      final reviewService = _TestReviewService();
      await tester.pumpWidget(
        _testPreloadedApp(
          authController: authController,
          detailsService: detailsService,
          reviewService: reviewService,
        ),
      );
      await tester.pump();

      final writeReview = find.byKey(const ValueKey('restaurant-write-review'));
      await tester.ensureVisible(writeReview);
      await tester.tap(writeReview);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
      expect(reviewService.submissions, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('login-phone')),
        '0500000000',
      );
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
      await tester.tap(find.byKey(const ValueKey('otp-submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('review-sheet-title')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('review-star-5')));
      await tester.enterText(
        find.byKey(const ValueKey('review-comment-field')),
        'تجربة ممتازة',
      );
      await tester.pump();
      final submit = find.byKey(const ValueKey('review-submit-button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(reviewService.submissions, [(42, 5, 'تجربة ممتازة')]);
      expect(detailsService.detailsRequests, 1);
      expect(find.text('تمت إضافة مراجعتك بنجاح'), findsOneWidget);
    },
  );

  testWidgets('ID-backed shared page shows loading then API details', (
    tester,
  ) async {
    final response = Completer<RestaurantDetailsDto>();
    final service = _TestRestaurantDetailsService((_) => response.future);
    addTearDown(service.close);

    await tester.pumpWidget(_testApp(service));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('restaurant-details-loading')),
      findsOneWidget,
    );

    response.complete(_detailsDto);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('restaurant-details-page')),
      findsOneWidget,
    );
    expect(find.text('مائدة الرياض'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('restaurant-details-reviews')),
        matching: find.text('التقييمات'),
      ),
      findsOneWidget,
    );
    expect(find.text('8 تقييمات'), findsOneWidget);
    // Cuisine, price and neighbourhood share one line.
    expect(find.textContaining('سعودي ·'), findsOneWidget);
  });

  testWidgets('ID-backed details error supports retry', (tester) async {
    var requestCount = 0;
    final retryResponse = Completer<RestaurantDetailsDto>();
    final service = _TestRestaurantDetailsService((_) async {
      requestCount++;
      if (requestCount == 1) {
        throw const ApiException('Failed.', statusCode: 500);
      }
      return retryResponse.future;
    });
    addTearDown(service.close);

    await tester.pumpWidget(_testApp(service));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('restaurant-details-error')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('restaurant-details-retry')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('restaurant-details-loading')),
      findsOneWidget,
    );
    retryResponse.complete(_detailsDto);
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(
      find.byKey(const ValueKey('restaurant-details-page')),
      findsOneWidget,
    );
  });

  testWidgets('new tabs and Thuraya Star explanation are localized', (
    tester,
  ) async {
    await tester.pumpWidget(_testPreloadedApp());
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.text('التقييمات'),
      ),
      findsOneWidget,
    );
    expect(find.text('الصور'), findsOneWidget);

    final star = find.byKey(const ValueKey('restaurant-details-thuraya-star'));
    await tester.ensureVisible(star);
    await tester.pumpAndSettle();
    await tester.tap(star);
    await tester.pumpAndSettle();
    await _openTab(tester, 'restaurant-details-thuraya-tab');

    expect(find.text('نظرة عامة'), findsOneWidget);
    expect(find.text('مراجعة ثريا'), findsOneWidget);
    expect(find.text('المنيو'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('restaurant-details-editorial-award')),
      findsOneWidget,
    );
    expect(find.text('وسام تمنحه ثريا لمطاعم مختارة.'), findsOneWidget);
  });

  testWidgets('rating-only community reviews omit an empty comment block', (
    tester,
  ) async {
    final reviewService = _ReviewListService([
      RestaurantReview(
        id: 7,
        restaurantId: 42,
        reviewerName: 'سارة',
        stars: 4,
        comment: null,
        createdAtUtc: DateTime.utc(2026, 10, 1),
      ),
    ]);
    await tester.pumpWidget(_testPreloadedApp(reviewService: reviewService));
    await tester.pump();

    final reviewsTab = find.byKey(const ValueKey('restaurant-details-reviews'));
    await tester.ensureVisible(reviewsTab);
    await tester.tap(reviewsTab);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('review-card-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('review-comment-7')), findsNothing);
  });

  testWidgets('restaurant details render in the light theme', (tester) async {
    await tester.pumpWidget(
      AuthScope(
        controller: _authController(),
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: RestaurantDetailsPage.fromDetails(details: _detailsDto),
        ),
      ),
    );
    await tester.pump();

    expect(
      Theme.of(tester.element(find.text('مائدة الرياض'))).brightness,
      Brightness.light,
    );
    expect(
      find.byKey(const ValueKey('restaurant-details-page')),
      findsOneWidget,
    );
  });

  testWidgets('restaurant identity and tabs render in English LTR', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        home: RestaurantDetailsPage.fromDetails(details: _detailsDto),
      ),
    );
    await tester.pump();

    final name = find.text('Riyadh Table');
    expect(name, findsOneWidget);
    expect(Directionality.of(tester.element(name)), TextDirection.ltr);
    expect(find.text('Thuraya Review'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(TabBar), matching: find.text('Reviews')),
      findsOneWidget,
    );
    expect(find.text('Photos'), findsOneWidget);
    await _openTab(tester, 'restaurant-details-thuraya-tab');
    expect(find.text('Overview'), findsOneWidget);
  });
  for (final (size, textScale) in const [
    (Size(320, 568), 1.6),
    (Size(390, 844), 1.0),
    (Size(844, 390), 1.0),
  ]) {
    testWidgets('photo preview fits one to six photos at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      for (var count = 1; count <= 6; count++) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _testPreloadedApp(
            details: RestaurantDetailsDto.fromJson({
              ...restaurantDetailsData,
              'photos': [
                for (var id = 1; id <= count; id++)
                  {
                    'id': id,
                    'url': 'assets/images/restaurant_details/cover.png?$id',
                    'displayOrder': id,
                    'isCoverPhoto': id == 1,
                  },
              ],
            }),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        // The hero pages through at most five photos.
        final pages = tester.widget<PageView>(_heroPages);
        expect(pages.childrenDelegate.estimatedChildCount, math.min(count, 5));
        for (var index = 0; index < math.min(count, 5); index++) {
          await _showHeroPage(tester, index);
          expect(
            find.byKey(ValueKey('restaurant-details-preview-$index')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  }

  testWidgets('header pages photos and keeps Star, name and rating in order', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testPreloadedApp(
        language: 'en',
        details: RestaurantDetailsDto.fromJson({
          ...restaurantDetailsData,
          'reviewSummary': {
            ...restaurantDetailsData['reviewSummary'] as Map<String, Object?>,
            'userRatingAverage': 4.0,
          },
          'photos': [
            for (var id = 1; id <= 3; id++)
              {
                'id': id,
                'url': 'assets/images/restaurant_details/cover.png?$id',
                'displayOrder': id,
                'isCoverPhoto': id == 1,
              },
          ],
        }),
      ),
    );
    await tester.pump();

    expect(find.text('1 / 3'), findsOneWidget);
    await tester.drag(_heroPages, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(tester.widget<PageView>(_heroPages).controller!.page, 1);

    // The Star sits above the name and apart from the community rating,
    // which always shows one decimal.
    final star = find.byKey(const ValueKey('restaurant-details-thuraya-star'));
    final name = find.text('Riyadh Table');
    final badge = find.descendant(
      of: star,
      matching: find.byType(ThurayaStarBadge),
    );
    // The visible badge, not just its tap area, clears the name.
    expect(
      tester.getBottomLeft(badge).dy,
      lessThanOrEqualTo(tester.getTopLeft(name).dy - 8),
    );
    expect(find.text('4.0'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('4.0')).dy,
      greaterThan(tester.getBottomLeft(name).dy),
    );

    await tester.tap(
      find.byKey(const ValueKey('restaurant-details-view-all-photos')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 3);
  });

  testWidgets('Photos tab keeps guest photos apart and labels them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testPreloadedApp(
        language: 'en',
        details: RestaurantDetailsDto.fromJson({
          ...restaurantDetailsData,
          'photos': [
            {
              'id': 1,
              'url': 'assets/images/restaurant_details/cover.png',
              'displayOrder': 1,
              'isCoverPhoto': true,
              'source': 'thuraya',
            },
            // A venue photo without a Thuraya source is still the venue's.
            {
              'id': 2,
              'url': 'assets/images/restaurant_details/gallery_food.jpeg',
              'displayOrder': 2,
              'isCoverPhoto': false,
            },
          ],
          'communityPhotos': [
            {
              'url': 'assets/images/restaurant_details/gallery_dining.jpeg',
              'source': 'community',
              'reviewId': 20,
              'photoId': 19,
            },
          ],
        }),
      ),
    );
    await tester.pump();
    await _openTab(tester, 'restaurant-details-photos-tab');

    final restaurant = find.byKey(
      const ValueKey('restaurant-photos-restaurant'),
    );
    // Below the 800 × 600 test screen until scrolled, so include offstage.
    final guests = find.byKey(
      const ValueKey('restaurant-photos-guests'),
      skipOffstage: false,
    );
    expect(
      find.descendant(
        of: restaurant,
        matching: find.text('Restaurant photos  2', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: guests,
        matching: find.text(
          'Guest photos  1',
          findRichText: true,
          skipOffstage: false,
        ),
      ),
      findsOneWidget,
    );
    final venuePhoto = find.byKey(
      const ValueKey('restaurant-gallery-image-0'),
      skipOffstage: false,
    );
    final guestPhoto = find.byKey(
      const ValueKey('restaurant-gallery-image-1'),
      skipOffstage: false,
    );
    await _scrollPhotosTo(tester, guestPhoto);
    // Measured once laid out: venue photo, then the guest heading, then
    // the guest photo.
    final guestsTop = tester.getTopLeft(guests).dy;
    expect(tester.getTopLeft(venuePhoto).dy, lessThan(guestsTop));
    expect(tester.getTopLeft(guestPhoto).dy, greaterThan(guestsTop));
    await tester.tap(guestPhoto);
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Guest photo'), findsOneWidget);
    await tester.tap(find.byTooltip('Report or block'));
    await tester.pumpAndSettle();
    expect(find.text('Report photo'), findsOneWidget);
    expect(find.text('Block user'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Previous photo'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('Guest photo'), findsNothing);
    expect(find.byTooltip('Report or block'), findsNothing);
  });

  testWidgets(
    'compact RTL details expose all tabs with enlarged text and no photos',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final details = RestaurantDetailsDto.fromJson({
        ...restaurantDetailsData,
        'nameArabic': 'مطعم مائدة الرياض للمأكولات السعودية المعاصرة',
        'photos': <Object>[],
      });
      final reviews = _ReviewListService(const []);
      await tester.pumpWidget(
        _testPreloadedApp(details: details, reviewService: reviews),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .getTopLeft(find.byKey(const ValueKey('restaurant-details-back')))
            .dy,
        greaterThan(28),
      );
      await _openTab(tester, 'restaurant-details-photos-tab');
      expect(
        find.byKey(const ValueKey('restaurant-photos-empty')),
        findsOneWidget,
      );
      await _openTab(tester, 'restaurant-details-reviews');
      expect(
        find.byKey(const ValueKey('restaurant-reviews-empty')),
        findsOneWidget,
      );
      expect(reviews.requests, [42]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('review loading, error and retry stay inside the Reviews tab', (
    tester,
  ) async {
    final reviews = _DelayedReviewService();
    await tester.pumpWidget(_testPreloadedApp(reviewService: reviews));
    final tab = find.byKey(const ValueKey('restaurant-details-reviews'));
    await tester.pump();
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(
      find.byKey(const ValueKey('restaurant-reviews-loading')),
      findsOneWidget,
    );

    reviews.firstRequest.completeError(const ApiException('Offline'));
    await tester.pumpAndSettle();
    final error = find.byKey(const ValueKey('restaurant-reviews-error'));
    expect(error, findsOneWidget);
    final retry = find.descendant(of: error, matching: find.byType(TextButton));
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('restaurant-reviews-empty')),
      findsOneWidget,
    );
    expect(reviews.requests, 2);
  });
}

final _heroPages = find.descendant(
  of: find.byKey(const ValueKey('restaurant-details-hero-image')),
  matching: find.byType(PageView),
);

Future<void> _showHeroPage(WidgetTester tester, int index) async {
  tester.widget<PageView>(_heroPages).controller!.jumpToPage(index);
  await tester.pump();
}

/// Scrolls the Photos tab like a finger would, so the whole page header
/// collapses first; `ensureVisible` cannot move the outer nested scroll.
Future<void> _scrollPhotosTo(WidgetTester tester, Finder target) async {
  final photos = find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is CustomScrollView &&
          '${widget.key}'.contains('restaurant-photos-scroll'),
    ),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(
    target.hitTestable(),
    150,
    scrollable: photos.first,
  );
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String id) async {
  final tab = find.byKey(ValueKey(id));
  if (tab.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      tab,
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('restaurant-details-page')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(tab);
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

class _DelayedReviewService extends RestaurantReviewService {
  final firstRequest = Completer<List<RestaurantReview>>();
  int requests = 0;

  @override
  Future<List<RestaurantReview>> getReviews(
    int restaurantId, {
    int? branchId,
  }) async {
    branches.add(branchId);
    return ++requests == 1 ? firstRequest.future : const [];
  }

  final branches = <int?>[];
}

final RestaurantDetailsDto _detailsDto = RestaurantDetailsDto.fromJson(
  restaurantDetailsData,
);

Widget _testApp(RestaurantDetailsService service) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light,
    home: RestaurantDetailsPage.fromId(
      restaurantId: 42,
      detailsService: service,
    ),
  );
}

Widget _testPreloadedApp({
  String language = 'ar',
  bool dark = false,
  RestaurantDetailsDto? details,
  RestaurantExternalActions? externalActions,
  RestaurantDetailsService? detailsService,
  RestaurantReviewService? reviewService,
  AuthSessionController? authController,
}) {
  return AuthScope(
    controller: authController ?? _authController(),
    child: MaterialApp(
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: dark ? AppTheme.dark : AppTheme.light,
      onGenerateRoute: (settings) {
        if (settings.name == AppRouteNames.restaurantReviews &&
            settings.arguments is RestaurantReviewsData &&
            reviewService != null) {
          return MaterialPageRoute<void>(
            builder: (_) => RestaurantReviewsPage.fromData(
              data: settings.arguments! as RestaurantReviewsData,
              reviewService: reviewService,
            ),
            settings: settings,
          );
        }
        return AppRouter.onGenerateRoute(settings);
      },
      home: RestaurantDetailsPage.fromDetails(
        details: details ?? _detailsDto,
        detailsService: detailsService,
        reviewService: reviewService,
        externalActions: externalActions,
      ),
    ),
  );
}

class _TestRestaurantDetailsService extends RestaurantDetailsService {
  _TestRestaurantDetailsService(this.loader);

  final Future<RestaurantDetailsDto> Function(int restaurantId) loader;

  @override
  Future<RestaurantDetailsDto> getDetails(int restaurantId, {int? branchId}) {
    return loader(restaurantId);
  }
}

class _TestExternalActions extends RestaurantExternalActions {
  int? directionsRestaurantId;
  int? sharedRestaurantId;
  Uri? menuUri;

  @override
  Future<bool> openMenu(Uri uri) async {
    menuUri = uri;
    return true;
  }

  @override
  Future<bool> openDirections(RestaurantDetailsDto restaurant) async {
    directionsRestaurantId = restaurant.id;
    return true;
  }

  @override
  Future<void> shareRestaurant(
    RestaurantDetailsDto restaurant, {
    String language = 'en',
    Rect? sharePositionOrigin,
  }) async {
    sharedRestaurantId = restaurant.id;
  }
}

class _FavoriteDetailsService extends RestaurantDetailsService {
  int detailsRequests = 0;
  final List<bool> favoriteTargets = [];

  @override
  Future<RestaurantDetailsDto> getDetails(
    int restaurantId, {
    int? branchId,
  }) async {
    detailsRequests++;
    return RestaurantDetailsDto.fromJson({
      ...restaurantDetailsData,
      'isFavorite': false,
    });
  }

  @override
  Future<RestaurantFavoriteDto> setFavorite(
    int restaurantId, {
    required bool isFavorite,
  }) async {
    favoriteTargets.add(isFavorite);
    return RestaurantFavoriteDto(
      restaurantId: restaurantId,
      userId: 1,
      isFavorite: isFavorite,
    );
  }
}

class _ReviewDetailsService extends RestaurantDetailsService {
  int detailsRequests = 0;

  @override
  Future<RestaurantDetailsDto> getDetails(
    int restaurantId, {
    int? branchId,
  }) async {
    detailsRequests++;
    return _detailsDto;
  }
}

class _TestReviewService extends RestaurantReviewService {
  final List<(int, int, String)> submissions = [];

  @override
  Future<bool> createReview({
    bool allowAiModeration = false,
    int? branchId,
    required int restaurantId,
    required int stars,
    required String comment,
  }) async {
    submissions.add((restaurantId, stars, comment));
    return true;
  }
}

class _ReviewListService extends RestaurantReviewService {
  _ReviewListService(this.reviews);

  final List<RestaurantReview> reviews;
  final List<int> requests = [];

  @override
  Future<List<RestaurantReview>> getReviews(
    int restaurantId, {
    int? branchId,
  }) async {
    requests.add(restaurantId);
    return reviews;
  }
}

AuthSessionController _authController() {
  final gateway = _DetailsAuthGateway();
  return AuthSessionController(
    authGateway: gateway,
    phoneOtpGateway: gateway,
    sessionStore: _DetailsSessionStore(),
    now: () => DateTime.utc(2026, 9, 8, 12),
  );
}

class _DetailsAuthGateway implements AuthGateway, PhoneOtpGateway {
  AuthResponse get _response => AuthResponse(
    isNewUser: false,
    user: const AuthUser(
      id: 1,
      name: 'User',
      email: 'user@example.com',
      phoneNumber: '+966500000000',
      role: 'User',
    ),
    accessToken: 'access',
    refreshToken: 'refresh',
    accessTokenExpiresAtUtc: DateTime.utc(2026, 9, 8, 12, 15),
    refreshTokenExpiresAtUtc: DateTime.utc(2026, 10, 8, 12),
  );

  @override
  Future<AuthResponse> loginWithPhone(String phoneNumber) async => _response;

  @override
  Future<PhoneOtpChallenge> requestPhoneOtp(String phoneNumber) async {
    return PhoneOtpChallenge(
      resendAvailableAtUtc: DateTime.utc(2026, 9, 8, 12, 1),
    );
  }

  @override
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  }) async => _response;

  @override
  Future<AuthResponse> completeRegistration({
    required String phoneNumber,
    required String name,
    required String email,
  }) async => _response;

  @override
  Future<AuthResponse> refresh(String refreshToken) async => _response;

  @override
  Future<void> logout(String refreshToken) async {}
}

class _DetailsSessionStore implements AuthSessionStore {
  @override
  Future<AuthSession?> read() async => null;

  @override
  Future<void> write(AuthSession session) async {}

  @override
  Future<void> clear() async {}
}
