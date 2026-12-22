import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('enlarged text never breaks a tab label inside a word', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 900),
          textScaler: TextScaler.linear(2),
        ),
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            bottomNavigationBar: ThurayaBottomNavigationBar(
              selectedTab: ThurayaNavigationTab.home,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The test font draws square glyphs, so only labels that fit at the
    // default size are meaningful here; both overflow at 200%.
    for (final label in ['Wheel', 'Account']) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      final scale = paragraph.textScaler.scale(12) / 12;
      // A caption line is 16 px at the default size.
      expect(paragraph.size.height, lessThan(16 * scale * 1.5), reason: label);
      // The label still grows with the system text size.
      expect(scale, greaterThan(1), reason: label);
      expect(scale, lessThan(2), reason: label);
    }
  });
}
