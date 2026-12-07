import 'package:flutter/material.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/features/account/presentation/widgets/account_choice_row.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class AccountLanguageSelector extends StatelessWidget {
  const AccountLanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppLocaleScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final selected = AppLanguage.fromCode(
      Localizations.localeOf(context).languageCode,
    );
    return AccountChoiceRow<AppLanguage>(
      icon: Icons.language_rounded,
      title: l10n.accountLanguage,
      choicesDirection: TextDirection.ltr,
      choiceWidth: 54,
      selected: selected,
      onSelected: (language) => _select(context, controller, language),
      choices: [
        for (final language in AppLanguage.values)
          (
            value: language,
            id: 'account-language-${language.code}',
            label: language == AppLanguage.english
                ? l10n.accountLanguageEnglish
                : l10n.accountLanguageArabic,
            child: Text(language.code.toUpperCase()),
          ),
      ],
    );
  }

  Future<void> _select(
    BuildContext context,
    AppLocaleController controller,
    AppLanguage language,
  ) async {
    try {
      await controller.select(language);
    } catch (_) {
      if (context.mounted && controller.value?.languageCode == language.code) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).languageSaveError),
            ),
          );
      }
    }
  }
}
