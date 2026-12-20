import 'dart:async';

import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_map_preview_card.dart';
import 'package:thuraya/features/home/services/restaurant_map_session_cache.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class RestaurantMapPreview extends StatefulWidget {
  const RestaurantMapPreview({
    super.key,
    required this.restaurant,
    required this.onTap,
    required this.onClose,
    this.detailsService,
  });

  final RestaurantMapMarker restaurant;
  final ValueChanged<RestaurantDetailsDto> onTap;
  final VoidCallback onClose;
  final RestaurantDetailsService? detailsService;

  @override
  State<RestaurantMapPreview> createState() => _RestaurantMapPreviewState();
}

class _RestaurantMapPreviewState extends State<RestaurantMapPreview> {
  late final RestaurantDetailsService _detailsService;
  late final StreamSubscription<RestaurantFavoriteDto> _favorites;
  late final bool _ownsDetailsService;
  RestaurantDetailsDto? _details;
  bool? _isFavorite;
  int? _favoriteUserId;
  int _requestGeneration = 0;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isUpdatingFavorite = false;

  @override
  void initState() {
    super.initState();
    RestaurantMapSessionCache.revision.addListener(_refresh);
    _favorites = RestaurantDetailsService.favoriteChanges.listen((favorite) {
      if (!mounted ||
          favorite.restaurantId != widget.restaurant.id ||
          favorite.userId != AuthScope.read(context).user?.id) {
        return;
      }
      setState(() {
        _favoriteUserId = favorite.userId;
        _isFavorite = favorite.isFavorite;
      });
    });
    _ownsDetailsService = widget.detailsService == null;
    _detailsService = widget.detailsService ?? RestaurantDetailsService();
    unawaited(_loadDetails());
  }

  @override
  void didUpdateWidget(covariant RestaurantMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.restaurant.markerId != widget.restaurant.markerId) {
      _details = null;
      _isFavorite = null;
      _favoriteUserId = null;
      _isLoading = true;
      _hasError = false;
      unawaited(_loadDetails());
    }
  }

  void _refresh() {
    if (mounted) unawaited(_loadDetails());
  }

  Future<void> _loadDetails() async {
    final requestGeneration = ++_requestGeneration;
    try {
      final details = await _detailsService.getDetails(
        widget.restaurant.id,
        branchId: widget.restaurant.branch?.id,
      );
      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }
      final currentUserId = AuthScope.read(context).user?.id;
      setState(() {
        _details = details;
        _isFavorite = details.isFavorite;
        _favoriteUserId = details.isFavorite == null ? null : currentUserId;
        _isLoading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _retry() {
    if (_isLoading) {
      return;
    }
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    unawaited(_loadDetails());
  }

  Future<void> _handleFavoriteTap() async {
    if (_isUpdatingFavorite) {
      return;
    }

    try {
      await AuthenticationGuard.requireAuthentication<void>(
        context,
        _toggleFavorite,
      );
    } catch (_) {
      if (mounted) {
        _showMessage(AppLocalizations.of(context).favoriteUpdateUnavailable);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isUpdatingFavorite || _details == null) {
      return;
    }

    final marker = widget.restaurant;
    setState(() => _isUpdatingFavorite = true);
    try {
      final currentUserId = AuthScope.read(context).user?.id;
      if (currentUserId == null) {
        throw const AuthenticationRequiredException(
          'Authentication is required.',
        );
      }

      if (_favoriteUserId != currentUserId || _isFavorite == null) {
        final refreshedDetails = await _detailsService.getDetails(
          marker.id,
          branchId: marker.branch?.id,
        );
        if (!mounted || widget.restaurant.markerId != marker.markerId) {
          return;
        }
        _details = refreshedDetails;
        _isFavorite = refreshedDetails.isFavorite;
        _favoriteUserId = refreshedDetails.isFavorite == null
            ? null
            : currentUserId;
      }

      final result = await _detailsService.setFavorite(
        marker.id,
        isFavorite: !(_isFavorite ?? false),
      );
      if (!mounted || widget.restaurant.markerId != marker.markerId) {
        return;
      }
      setState(() {
        _isFavorite = result.isFavorite;
        _favoriteUserId = currentUserId;
      });
    } on AuthenticationRequiredException {
      _favoriteUserId = null;
      _isFavorite = null;
      rethrow;
    } finally {
      if (mounted) {
        setState(() => _isUpdatingFavorite = false);
      }
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _favorites.cancel();
    RestaurantMapSessionCache.revision.removeListener(_refresh);
    _requestGeneration++;
    if (_ownsDetailsService) {
      _detailsService.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;
    if (details != null) {
      return RestaurantMapPreviewCard(
        restaurant: details,
        isFavorite: _isFavorite,
        isUpdatingFavorite: _isUpdatingFavorite,
        onTap: () {
          if (_isUpdatingFavorite) return;
          final favorite = _isFavorite;
          widget.onTap(
            favorite == null || favorite == details.isFavorite
                ? details
                : details.withFavorite(favorite),
          );
        },
        onFavoriteTap: _handleFavoriteTap,
        onClose: widget.onClose,
      );
    }

    return _RestaurantPreviewStatusCard(
      restaurant: widget.restaurant,
      isLoading: _isLoading,
      hasError: _hasError,
      onRetry: _retry,
      onClose: widget.onClose,
    );
  }
}

class _RestaurantPreviewStatusCard extends StatelessWidget {
  const _RestaurantPreviewStatusCard({
    required this.restaurant,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
    required this.onClose,
  });

  final RestaurantMapMarker restaurant;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Material(
      key: ValueKey(
        hasError ? 'restaurant-preview-error' : 'restaurant-preview-loading',
      ),
      color: context.colors.surface,
      elevation: 3,
      shadowColor: HomeDesign.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HomeDesign.cardRadius),
        side: BorderSide(color: context.colors.panelBorder),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 5, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.panel,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: isLoading
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.colors.primary,
                        ),
                      )
                    : Icon(
                        Icons.wifi_off_rounded,
                        size: 20,
                        color: context.colors.textSecondary,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.localizedName(language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.styles.homeCardTitle,
                    ),
                    Text(
                      isLoading
                          ? l10n.loadingRestaurantDetails
                          : l10n.restaurantDetailsUnavailable,
                      style: context.styles.homeCategory,
                    ),
                    if (hasError)
                      TextButton(
                        key: const ValueKey('restaurant-preview-retry'),
                        onPressed: onRetry,
                        child: Text(l10n.retry),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('restaurant-preview-close'),
              tooltip: MaterialLocalizations.of(context).closeButtonLabel,
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
