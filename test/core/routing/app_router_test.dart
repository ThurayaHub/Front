import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';

void main() {
  test(
    'a branch deep link survives restart and conflicting parents are rejected',
    () {
      const path = '/restaurant-details?id=42&branchId=108';
      final route = AppRouter.onGenerateRoute(const RouteSettings(name: path));
      expect(route.settings.name, path);
      expect(route.settings.arguments, 42);
      final mismatch = AppRouter.onGenerateRoute(
        const RouteSettings(name: path, arguments: RestaurantTarget(7, 108)),
      );
      expect(mismatch.settings.name, isNot(path));
    },
  );

  test('restaurant details URL keeps a restart-safe restaurant ID', () {
    final route = AppRouter.onGenerateRoute(
      const RouteSettings(name: AppRouteNames.restaurantDetails, arguments: 42),
    );

    expect(route.settings.name, '/restaurant-details?id=42');
    expect(route.settings.arguments, 42);
  });

  test('restaurant details route restores its ID from the browser URL', () {
    final route = AppRouter.onGenerateRoute(
      const RouteSettings(name: '/restaurant-details?id=42'),
    );

    expect(route.settings.name, '/restaurant-details?id=42');
    expect(route.settings.arguments, 42);
  });

  test('legacy argument-less restaurant URL safely returns home', () {
    final route = AppRouter.onGenerateRoute(
      const RouteSettings(name: AppRouteNames.restaurantDetails),
    );

    expect(route.settings.name, AppRouteNames.home);
  });
}
