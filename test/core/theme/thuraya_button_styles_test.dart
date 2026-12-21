import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';

void main() {
  Future<BuildContext> pumpContext(WidgetTester tester, ThemeData theme) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  for (final (name, theme, colors) in [
    ('light', AppTheme.light, AppColors.light),
    ('dark', AppTheme.dark, AppColors.dark),
  ]) {
    testWidgets('$name: primary and secondary resolve their states', (
      tester,
    ) async {
      final context = await pumpContext(tester, theme);
      final primary = ThurayaButtonStyles.primary(context);
      final secondary = ThurayaButtonStyles.secondary(context);
      const none = <WidgetState>{};
      const disabled = {WidgetState.disabled};
      const focused = {WidgetState.focused};

      expect(primary.backgroundColor!.resolve(none), colors.primary);
      expect(primary.foregroundColor!.resolve(none), colors.onPrimary);
      expect(primary.backgroundColor!.resolve(disabled), colors.panel);
      expect(primary.foregroundColor!.resolve(disabled), colors.textMuted);
      expect(primary.side!.resolve(none), isNull);
      expect(primary.side!.resolve(focused)!.width, 2);

      expect(secondary.backgroundColor!.resolve(none), colors.selection);
      expect(secondary.foregroundColor!.resolve(none), colors.primary);
      expect(secondary.side!.resolve(focused)!.color, colors.primary);

      expect(primary.minimumSize!.resolve(none)!.height, AppSizes.buttonHeight);
      expect(
        ThurayaButtonStyles.tertiary(context).minimumSize!.resolve(none),
        const Size(AppSizes.minTarget, AppSizes.minTarget),
      );
    });

    testWidgets('$name: selected chips are filled and checked', (tester) async {
      final context = await pumpContext(tester, theme);
      final chips = ThurayaButtonStyles.chips(context);
      const selected = {WidgetState.selected};

      expect(chips.showCheckmark, isTrue);
      expect(chips.color!.resolve(selected), colors.primary);
      expect(chips.color!.resolve({}), colors.panel);
      expect(
        WidgetStateProperty.resolveAs(chips.labelStyle!.color, selected),
        colors.onPrimary,
      );
    });
  }

  testWidgets('a styled FilledButton keeps a 48 px touch target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Center(
            child: FilledButton(
              style: ThurayaButtonStyles.secondary(context),
              onPressed: () {},
              child: const Text('Directions'),
            ),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.height, greaterThanOrEqualTo(AppSizes.minTarget));
    expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
  });
}
