import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';

/// A compact photo-led collection entry using the discovery card's styling.
class ProfileRestaurantTile extends StatelessWidget {
  const ProfileRestaurantTile({
    super.key,
    required this.photoUrl,
    required this.onOpen,
    required this.details,
    required this.action,
    this.footer,
  });

  final String? photoUrl;
  final VoidCallback? onOpen;
  final Widget details;
  final Widget action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth < 300 ? 66.0 : 84.0;
          return Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox.square(
                        dimension: size,
                        child: HomeVenuePhoto(
                          source: photoUrl,
                          webHtmlElementStrategy:
                              WebHtmlElementStrategy.fallback,
                          cacheWidth:
                              (size * MediaQuery.devicePixelRatioOf(context))
                                  .round(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: details,
                      ),
                    ),
                    action,
                  ],
                ),
                if (footer != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                    child: footer!,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );
}
