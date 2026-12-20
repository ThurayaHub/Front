import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/profile_controllers.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_restaurant_tile.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ProfileFavoritesPage extends StatefulWidget {
  const ProfileFavoritesPage({super.key, this.controller});

  final FavoritesController? controller;

  @override
  State<ProfileFavoritesPage> createState() => _ProfileFavoritesPageState();
}

class _ProfileFavoritesPageState extends State<ProfileFavoritesPage> {
  late final FavoritesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? FavoritesController();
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

  Future<void> _remove(ProfileFavoriteRestaurantDto restaurant) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showProfileConfirmation(
      context,
      title: l10n.profileFavoriteRemoveTitle,
      message: restaurant.localizedName(l10n.localeName),
      actionLabel: l10n.profileRemoveFavorite,
      actionKey: const ValueKey('profile-confirm-favorite-removal'),
    );
    if (!mounted || !confirmed) return;
    var removed = false;
    final authenticated = await runProtectedProfileAction(context, () async {
      removed = await _controller.removeFavorite(restaurant.restaurantId);
    });
    if (!mounted) return;
    if (!authenticated) {
      leavePrivateArea(context);
    } else if (!removed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).favoriteRemoveError),
        ),
      );
    }
  }

  Future<void> _open(int id) async {
    await Navigator.of(
      context,
    ).pushNamed(AppRouteNames.restaurantDetailsFor(id), arguments: id);
    if (mounted) await _load(refresh: true);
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
      key: const ValueKey('profile-favorites-page'),
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            ProfilePageHeader(title: l10n.myFavorites),
            Expanded(
              child: ProfileContentWidth(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final favorites = _controller.favorites;
                    final status = _controller.status;
                    if (favorites.isEmpty) {
                      return switch (status) {
                        ProfileLoadStatus.loading || ProfileLoadStatus.idle =>
                          const ProfileLoadingSkeleton(),
                        ProfileLoadStatus.error => ProfileErrorState(
                          onRetry: _load,
                        ),
                        ProfileLoadStatus.ready => ProfileEmptyState(
                          key: const ValueKey('favorites-empty'),
                          icon: Icons.favorite_border_rounded,
                          title: l10n.favoritesEmptyTitle,
                          subtitle: l10n.favoritesEmptySubtitle,
                          onExplore: () => leavePrivateArea(context),
                          onRefresh: () => _load(refresh: true),
                        ),
                      };
                    }
                    return RefreshIndicator(
                      onRefresh: () => _load(refresh: true),
                      child: ListView.separated(
                        key: const ValueKey('favorites-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount:
                            favorites.length +
                            (status == ProfileLoadStatus.error ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          if (status == ProfileLoadStatus.error && index == 0) {
                            return ProfileErrorState(
                              onRetry: () => _load(refresh: true),
                            );
                          }
                          final restaurant =
                              favorites[index -
                                  (status == ProfileLoadStatus.error ? 1 : 0)];
                          final id = restaurant.restaurantId;
                          final neighborhood = restaurant.localizedNeighborhood(
                            language,
                          );
                          final price = restaurant.priceLevelName?.trim() ?? '';
                          final metadata = [
                            if (!restaurant.available) l10n.branchUnavailable,
                            if (restaurant.branchCount > 1)
                              l10n.branchCountLabel(restaurant.branchCount),
                            if (restaurant.branch?.label(language).isNotEmpty ==
                                true)
                              restaurant.branch!.label(language),
                            if (neighborhood.isNotEmpty) neighborhood,
                            if (price.isNotEmpty)
                              HomeDesign.priceLabel(l10n, price),
                          ];
                          final rating = restaurant.userRatingAverage
                              ?.clamp(0, 5)
                              .toDouble();
                          final removing = _controller.removingRestaurantIds
                              .contains(id);
                          return ProfileRestaurantTile(
                            key: ValueKey('favorite-$id'),
                            photoUrl: restaurant.mainPhotoUrl,
                            onOpen: restaurant.available
                                ? () => _open(id)
                                : null,
                            details: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  restaurant.localizedName(language),
                                  style: context.styles.homeCardTitle,
                                ),
                                if (metadata.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    metadata.join(
                                      language == 'ar' ? '، ' : ' · ',
                                    ),
                                    style: context.styles.homeCategory,
                                  ),
                                ],
                                if (rating != null ||
                                    restaurant.hasThurayaStar) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 5,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (rating != null)
                                        HomeVenueRating(
                                          rating: rating,
                                          isThuraya: false,
                                        ),
                                      if (restaurant.hasThurayaStar)
                                        ThurayaStarBadge(
                                          key: ValueKey(
                                            'favorite-thuraya-star-$id',
                                          ),
                                          hasThurayaStar: true,
                                          size: 18,
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                            action: IconButton(
                              key: ValueKey('favorite-remove-$id'),
                              tooltip: l10n.removeFavorite,
                              onPressed: removing
                                  ? null
                                  : () => _remove(restaurant),
                              constraints: const BoxConstraints.tightFor(
                                width: 48,
                                height: 48,
                              ),
                              icon: removing
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      Icons.favorite_rounded,
                                      size: 21,
                                      color: context.colors.primary,
                                    ),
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
