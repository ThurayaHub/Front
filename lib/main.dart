import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:thuraya/app.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    MapLibreMap.webLibrarySource = const MapLibreJsSource.urls(
      scriptUrl: './maplibre_locale.mjs',
      styleUrl: 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.css',
    );
  }
  final authController = AuthSessionController.instance;
  final localeController = AppLocaleController();
  final themeController = AppThemeController();
  ApiClient.defaultAuthorizationDelegate = authController;
  final sessionRestoration = authController.restoreSession();
  await Future.wait([localeController.restore(), themeController.restore()]);
  runApp(
    ThurayaApp(
      authController: authController,
      localeController: localeController,
      themeController: themeController,
    ),
  );
  await sessionRestoration;
}
