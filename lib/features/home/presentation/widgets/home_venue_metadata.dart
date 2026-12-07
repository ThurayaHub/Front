import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/restaurant_image.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class HomeVenuePhoto extends StatelessWidget {
  const HomeVenuePhoto({
    super.key,
    required this.source,
    this.imageKey,
    this.fallbackKey,
    this.cacheWidth,
    this.placeholderIcon = Icons.restaurant_menu_rounded,
    this.webHtmlElementStrategy = WebHtmlElementStrategy.never,
  });

  final String? source;
  final Key? imageKey;
  final Key? fallbackKey;
  final int? cacheWidth;
  final IconData placeholderIcon;
  final WebHtmlElementStrategy webHtmlElementStrategy;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RestaurantImage(
      source: source,
      imageKey: imageKey,
      cacheWidth: cacheWidth,
      webHtmlElementStrategy: webHtmlElementStrategy,
      fallback: ColoredBox(
        key: fallbackKey,
        color: context.colors.panel,
        child: Center(
          child: Icon(
            placeholderIcon,
            color: context.colors.textSecondary,
            size: 28,
          ),
        ),
      ),
    ),
  );
}

class HomeVenueRating extends StatelessWidget {
  const HomeVenueRating({
    super.key,
    required this.rating,
    required this.isThuraya,
    this.count,
    this.semanticLabel,
  });

  final double rating;
  final bool isThuraya;
  final int? count;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = rating.toStringAsFixed(1);
    final label =
        semanticLabel ??
        (isThuraya ? l10n.thurayaRatingLabel : l10n.communityRating);
    return Semantics(
      label: count == null ? '$label $value' : '$label $value ($count)',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (isThuraya)
            Text(
              label,
              style: context.styles.cardMetadata.copyWith(
                color: context.colors.textSecondary,
              ),
            )
          else
            Icon(
              Icons.star_rounded,
              size: 15,
              color: context.colors.textSecondary,
            ),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: context.styles.rating,
          ),
          if (count != null)
            Text(
              '($count)',
              textDirection: TextDirection.ltr,
              style: context.styles.cardMetadata.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
