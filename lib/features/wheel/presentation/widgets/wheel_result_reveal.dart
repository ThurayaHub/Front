import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/core/widgets/thuraya_result_reveal.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

enum WheelResultAction { dismiss, spinAgain }

class WheelResultReveal extends StatelessWidget {
  const WheelResultReveal({super.key, required this.result});

  final String result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ThurayaResultReveal(
      isReady: true,
      logoKey: const ValueKey('wheel-reveal-logo'),
      entranceKey: const ValueKey('wheel-result-entrance'),
      child: Column(
        key: const ValueKey('wheel-result'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: ThurayaLogo(width: 38, height: 44, semanticLabel: null),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.yourWheelChoice,
            textAlign: TextAlign.center,
            style: context.styles.screenSubtitle.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            result,
            key: const ValueKey('wheel-result-value'),
            textAlign: TextAlign.center,
            style: context.styles.detailsTitle,
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const ValueKey('wheel-result-spin-again'),
            style: ThurayaResultReveal.primaryActionStyle(context),
            onPressed: () =>
                Navigator.pop(context, WheelResultAction.spinAgain),
            child: Text(l10n.wheelSpinAgain),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const ValueKey('wheel-result-dismiss'),
            style: ThurayaResultReveal.secondaryActionStyle(context),
            onPressed: () => Navigator.pop(context, WheelResultAction.dismiss),
            child: Text(
              l10n.wheelDismissResult,
              style: TextStyle(color: context.colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
