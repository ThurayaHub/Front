import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/theme/app_theme_controller.dart';
import 'package:thuraya/features/startup/presentation/thuraya_startup_screen.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ThurayaApp extends StatefulWidget {
  const ThurayaApp({
    super.key,
    this.authController,
    this.localeController,
    this.themeController,
  });

  final AuthSessionController? authController;
  final AppLocaleController? localeController;
  final AppThemeController? themeController;

  @override
  State<ThurayaApp> createState() => _ThurayaAppState();
}

class _ThurayaAppState extends State<ThurayaApp> {
  late final _defaultLocale = AppLocaleController();
  late final _defaultTheme = AppThemeController();

  @override
  void dispose() {
    _defaultLocale.dispose();
    _defaultTheme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.authController ?? AuthSessionController.instance;
    final locale = widget.localeController ?? _defaultLocale;
    final theme = widget.themeController ?? _defaultTheme;
    return AuthScope(
      controller: controller,
      child: AppLocaleScope(
        controller: locale,
        child: AppThemeScope(
          controller: theme,
          child: ListenableBuilder(
            listenable: Listenable.merge([locale, theme]),
            builder: (context, _) => MaterialApp(
              locale: locale.value,
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: theme.value,
              localeListResolutionCallback:
                  AppLocaleController.resolveDeviceLocale,
              initialRoute: AppRouteNames.home,
              onGenerateRoute: AppRouter.onGenerateRoute,
              builder: (context, child) {
                final auth = AuthScope.watch(context);
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: _systemBars(context),
                  child: auth.isRestoring
                      ? const ThurayaStartupScreen()
                      : child ?? const SizedBox.shrink(),
                );
              },
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      ),
    );
  }

  // Pages without an app bar, such as the map, still need readable status and
  // navigation bar icons when the app's theme differs from the device's.
  SystemUiOverlayStyle _systemBars(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final icons = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: brightness,
      statusBarIconBrightness: icons,
      systemNavigationBarColor: context.colors.background,
      systemNavigationBarIconBrightness: icons,
    );
  }
}
