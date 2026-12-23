import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/profile_controllers.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_contact_sheet.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_restaurant_tile.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/create_restaurant_review_sheet.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ProfileReviewsPage extends StatefulWidget {
  const ProfileReviewsPage({super.key, this.controller});

  final ReviewsController? controller;

  @override
  State<ProfileReviewsPage> createState() => _ProfileReviewsPageState();
}

class _ProfileReviewsPageState extends State<ProfileReviewsPage> {
  late final ReviewsController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ReviewsController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load({bool refresh = false}) async {
    final authenticated = await runProtectedProfileAction(
      context,
      () => _controller.load(refresh: refresh),
    );
    if (!authenticated && mounted) leavePrivateArea(context);
  }

  Future<void> _edit(ProfileReviewDto review) async {
    if (_editing) return;
    _editing = true;
    bool published = false;
    final language = Localizations.localeOf(context).languageCode;
    final saved = await showProfileSheet<bool>(
      context,
      (_) => CreateRestaurantReviewSheet(
        restaurantName:
            review.branch?.title(
              review.localizedRestaurantName(language),
              language,
            ) ??
            review.localizedRestaurantName(language),
        initialStars: review.rating,
        initialComment: review.comment,
        onSubmit: (stars, comment, allowAi) async {
          final submitted =
              await AuthenticationGuard.requireAuthentication<bool>(
                context,
                () async {
                  published = await _controller.updateReview(
                    review,
                    stars,
                    comment,
                    allowAi,
                  );
                  return true;
                },
              );
          if (submitted != true) {
            throw const ApiException('Review update cancelled.');
          }
        },
      ),
    );
    _editing = false;
    if (mounted && saved == true) {
      await _load(refresh: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              published
                  ? AppLocalizations.of(context).profileReviewUpdated
                  : AppLocalizations.of(context).modHeld,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      key: const ValueKey('profile-reviews-page'),
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            ProfilePageHeader(title: l10n.myReviews),
            Expanded(
              child: ProfileContentWidth(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final status = _controller.status;
                    final reviews = _controller.reviews;
                    if (reviews.isEmpty) {
                      return switch (status) {
                        ProfileLoadStatus.loading || ProfileLoadStatus.idle =>
                          const ProfileLoadingSkeleton(),
                        ProfileLoadStatus.error => ProfileErrorState(
                          onRetry: _load,
                        ),
                        ProfileLoadStatus.ready => ProfileEmptyState(
                          key: const ValueKey('profile-reviews-empty'),
                          icon: Icons.chat_bubble_outline_rounded,
                          title: l10n.reviewsEmptyTitle,
                          subtitle: l10n.reviewsEmptySubtitle,
                          onExplore: () => leavePrivateArea(context),
                          onRefresh: () => _load(refresh: true),
                        ),
                      };
                    }
                    return RefreshIndicator(
                      onRefresh: () => _load(refresh: true),
                      child: ListView.separated(
                        key: const ValueKey('profile-reviews-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount:
                            reviews.length +
                            (status == ProfileLoadStatus.error ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          if (status == ProfileLoadStatus.error && index == 0) {
                            return ProfileErrorState(
                              onRetry: () => _load(refresh: true),
                            );
                          }
                          final review =
                              reviews[index -
                                  (status == ProfileLoadStatus.error ? 1 : 0)];
                          final id = review.restaurantId;
                          final comment = review.comment?.trim() ?? '';
                          final date = MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(review.createdAtUtc.toLocal());
                          return ProfileRestaurantTile(
                            key: ValueKey('profile-review-${review.reviewId}'),
                            photoUrl: review.restaurantMainPhotoUrl,
                            onOpen: !review.available
                                ? null
                                : () => Navigator.of(context).pushNamed(
                                    AppRouteNames.restaurantDetailsFor(
                                      id,
                                      branchId: review.branch?.id,
                                    ),
                                    arguments: id,
                                  ),
                            details: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review.localizedRestaurantName(language),
                                  style: context.styles.homeCardTitle,
                                ),
                                const SizedBox(height: 4),
                                if (review.branch?.label(language).isNotEmpty ==
                                    true)
                                  Text(
                                    review.branch!.label(language),
                                    style: context.styles.homeCategory,
                                  ),
                                if (!review.available)
                                  Text(l10n.branchUnavailable),
                                Text(date, style: context.styles.homeCategory),
                                const SizedBox(height: 5),
                                HomeVenueRating(
                                  rating: review.rating.clamp(0, 5).toDouble(),
                                  isThuraya: false,
                                  semanticLabel: l10n.yourRating,
                                ),
                              ],
                            ),
                            action: IconButton(
                              key: ValueKey(
                                'profile-edit-review-${review.reviewId}',
                              ),
                              onPressed: review.available
                                  ? () => _edit(review)
                                  : null,
                              tooltip: l10n.profileEditReview,
                              constraints: const BoxConstraints.tightFor(
                                width: 48,
                                height: 48,
                              ),
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: context.colors.primary,
                              ),
                            ),
                            footer: comment.isEmpty
                                ? null
                                : Text(
                                    comment,
                                    style: context.styles.detailsBody,
                                  ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
