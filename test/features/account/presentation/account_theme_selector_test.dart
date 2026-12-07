import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_theme_controller.dart';
import 'package:thuraya/features/account/presentation/widgets/account_theme_selector.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  for (final (language, labels) in [
    ('ar', ['فاتح', 'داكن', 'تلقائي']),
    ('en', ['Light', 'Dark', 'Automatic']),
  ]) {
    testWidgets('chooses and saves the theme on a compact phone ($language)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      FlutterSecureStorage.setMockInitialValues({});
      final controller = AppThemeController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        AppThemeScope(
          controller: controller,
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: AccountThemeSelector(),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text(labels[2]), findsOneWidget);

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final choice = find.byKey(ValueKey('account-theme-${mode.name}'));
        final size = tester.getSize(choice);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        await tester.tap(choice);
        await tester.pumpAndSettle();
        expect(controller.value, mode);
        expect(
          find.text(labels[mode == ThemeMode.light ? 0 : 1]),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
      final laterLaunch = AppThemeController();
      addTearDown(laterLaunch.dispose);
      await laterLaunch.restore();
      expect(laterLaunch.value, ThemeMode.dark);
    });
  }
}
