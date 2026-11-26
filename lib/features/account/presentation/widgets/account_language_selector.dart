import 'package:flutter/material.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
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
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
        child: Row(
          children: [
            const Icon(
              Icons.language_rounded,
              size: 22,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.accountLanguage,
                style: AppTextStyles.homeCardTitle,
              ),
            ),
            const SizedBox(width: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: 108,
                child: Material(
                  color: AppColors.panel,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: AnimatedAlign(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            alignment: selected == AppLanguage.arabic
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: const FractionallySizedBox(
                              widthFactor: .5,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFFEAEAF8),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(11),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final language in AppLanguage.values)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: selected == language,
                                label: language == AppLanguage.english
                                    ? l10n.accountLanguageEnglish
                                    : l10n.accountLanguageArabic,
                                child: InkWell(
                                  key: ValueKey(
                                    'account-language-${language.code}',
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () =>
                                      _select(context, controller, language),
                                  child: ExcludeSemantics(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: Center(
                                        child: AnimatedDefaultTextStyle(
                                          duration: duration,
                                          curve: Curves.easeOutCubic,
                                          style: AppTextStyles.homeCategory
                                              .copyWith(
                                                fontFamily:
                                                    AppTextStyles.fontFamily,
                                                color: selected == language
                                                    ? AppColors.primary
                                                    : AppColors.textSecondary,
                                                fontWeight: selected == language
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                          child: Text(
                                            language.code.toUpperCase(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
