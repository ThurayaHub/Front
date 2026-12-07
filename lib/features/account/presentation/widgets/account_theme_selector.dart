import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_theme_controller.dart';
import 'package:thuraya/features/account/presentation/widgets/account_choice_row.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class AccountThemeSelector extends StatelessWidget {
  const AccountThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppThemeScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final choices = <AccountChoice<ThemeMode>>[
      for (final (mode, label, icon) in [
        (ThemeMode.light, l10n.accountThemeLight, Icons.light_mode_outlined),
        (ThemeMode.dark, l10n.accountThemeDark, Icons.dark_mode_outlined),
        (
          ThemeMode.system,
          l10n.accountThemeAutomatic,
          Icons.brightness_auto_outlined,
        ),
      ])
        (
          value: mode,
          id: 'account-theme-${mode.name}',
          label: label,
          child: Icon(icon),
        ),
    ];
    return AccountChoiceRow<ThemeMode>(
      icon: Icons.contrast_rounded,
      title: l10n.accountTheme,
      subtitle: choices.firstWhere((c) => c.value == controller.value).label,
      choices: choices,
      selected: controller.value,
      onSelected: (mode) => _select(context, controller, mode),
    );
  }

  Future<void> _select(
    BuildContext context,
    AppThemeController controller,
    ThemeMode mode,
  ) async {
    try {
      await controller.select(mode);
    } catch (_) {
      if (context.mounted && controller.value == mode) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).themeSaveError),
            ),
          );
      }
    }
  }
}
