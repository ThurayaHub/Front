import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/features/startup/presentation/thuraya_startup_screen.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ThurayaApp extends StatefulWidget {
  const ThurayaApp({super.key, this.authController, this.localeController});

  final AuthSessionController? authController;
  final AppLocaleController? localeController;

  @override
  State<ThurayaApp> createState() => _ThurayaAppState();
}

class _ThurayaAppState extends State<ThurayaApp> {
  late final _defaultLocale = AppLocaleController();

  @override
  void dispose() {
    _defaultLocale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.authController ?? AuthSessionController.instance;
    final locale = widget.localeController ?? _defaultLocale;
    return AuthScope(
      controller: controller,
      child: AppLocaleScope(
        controller: locale,
        child: ValueListenableBuilder<Locale?>(
          valueListenable: locale,
          builder: (context, selectedLocale, _) => MaterialApp(
            locale: selectedLocale,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: AppTheme.light,
            darkTheme: AppTheme.light,
            themeMode: ThemeMode.light,
            localeListResolutionCallback:
                AppLocaleController.resolveDeviceLocale,
            initialRoute: AppRouteNames.home,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) {
              final auth = AuthScope.watch(context);
              return auth.isRestoring
                  ? const ThurayaStartupScreen()
                  : child ?? const SizedBox.shrink();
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
    );
  }
}
