import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/rating_stars.dart';
import 'package:thuraya/core/widgets/restaurant_image.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_arabic_labels.dart';
import 'package:thuraya/features/home/services/current_location_service.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/presentation/restaurant_detail_photo.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_details_service.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_external_actions.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/create_restaurant_review_sheet.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/moderation_menu.dart';
import 'package:thuraya/features/restaurant_reviews/services/moderation_service.dart';
import 'package:thuraya/features/restaurant_reviews/services/restaurant_review_service.dart';
import 'package:thuraya/features/restaurants/models/restaurant.dart';
import 'package:thuraya/features/restaurants/models/restaurant_review.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

part 'restaurant_details_branch.dart';
part 'restaurant_details_gallery.dart';
part 'restaurant_details_sections.dart';

class RestaurantDetailsPage extends StatefulWidget {
  const RestaurantDetailsPage({
    super.key,
    required this.restaurant,
    this.origin,
    this.detailsService,
    this.reviewService,
    this.externalActions,
  }) : branchId = null,
       restaurantId = null,
       details = null;

  const RestaurantDetailsPage.fromId({
    super.key,
    this.branchId,
    required this.restaurantId,
    this.origin,
    this.detailsService,
    this.reviewService,
    this.externalActions,
  }) : restaurant = null,
       details = null;

  const RestaurantDetailsPage.fromDetails({
    super.key,
    required this.details,
    this.origin,
    this.detailsService,
    this.reviewService,
    this.externalActions,
  }) : restaurant = null,
       branchId = null,
       restaurantId = null;

  final CurrentCoordinates? origin;
  final Restaurant? restaurant;
  final int? branchId;
  final int? restaurantId;
  final RestaurantDetailsDto? details;
  final RestaurantDetailsService? detailsService;
  final RestaurantReviewService? reviewService;
  final RestaurantExternalActions? externalActions;

  @override
  State<RestaurantDetailsPage> createState() => _RestaurantDetailsPageState();
}

enum _ReviewStatus { idle, loading, ready, error }

class _RestaurantDetailsPageState extends State<RestaurantDetailsPage> {
  late final RestaurantDetailsService _detailsService;
  late final RestaurantReviewService _reviewService;
  late final RestaurantExternalActions _externalActions;
  late final bool _ownsDetailsService;
  late final bool _ownsReviewService;
  RestaurantDetailsDto? _details;
  bool? _isFavorite;
  int? _favoriteUserId;
  bool _isLoading = false;
  bool _switching = false;
  int? get _branchId => _details?.branch?.id ?? widget.branchId;

  Future<void> _switchBranch(int id, {required bool reviewsOpen}) async {
    final current = _details;
    if (current == null ||
        id == _branchId ||
        _switching ||
        _isUpdatingFavorite) {
      return;
    }
    final generation = ++_loadGeneration;
    final previousStatus = _reviewStatus;
    _reviewsGeneration++;
    setState(() => _switching = true);
    try {
      final next = await _detailsService.selectBranch(current, id);
      if (!mounted || generation != _loadGeneration) return;
      if (next.id != current.id || next.branch?.id != id) {
        throw const FormatException();
      }
      setState(() {
        _details = next;
        _reviews = const [];
        _reviewStatus = _ReviewStatus.idle;
        _switching = false;
      });
      if (reviewsOpen) unawaited(_loadReviews());
      if (kIsWeb && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(
          SystemNavigator.routeInformationUpdated(
            uri: Uri.parse(
              AppRouteNames.restaurantDetailsFor(next.id, branchId: id),
            ),
            replace: true,
          ),
        );
      }
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _switching = false);
      if (previousStatus == _ReviewStatus.loading) {
        unawaited(_loadReviews(force: true));
      }
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.branchUnavailable),
          action: SnackBarAction(
            label: l10n.retry,
            onPressed: () {
              if (mounted && _details == current) {
                _switchBranch(id, reviewsOpen: reviewsOpen);
              }
            },
          ),
        ),
      );
    }
  }

  bool _isUpdatingFavorite = false;
  int _loadGeneration = 0;
  int _reviewsGeneration = 0;
  _ReviewStatus _reviewStatus = _ReviewStatus.idle;
  List<RestaurantReview> _reviews = const [];

  int? get _restaurantId =>
      _details?.id ?? widget.restaurantId ?? widget.restaurant?.id;

  @override
  void initState() {
    super.initState();
    _ownsDetailsService = widget.detailsService == null;
    _detailsService = widget.detailsService ?? RestaurantDetailsService();
    ModerationService.revision.addListener(_moderationChanged);
    _ownsReviewService = widget.reviewService == null;
    _reviewService = widget.reviewService ?? RestaurantReviewService();
    _externalActions =
        widget.externalActions ?? const RestaurantExternalActions();
    _details = widget.details;
    _isFavorite = widget.details?.isFavorite;
    if (widget.restaurant != null) {
      _reviews = widget.restaurant!.reviews
          .where((review) => review.isPublished)
          .toList(growable: false);
      _reviewStatus = _ReviewStatus.ready;
    }
    if (widget.restaurantId != null) {
      _isLoading = true;
      unawaited(_loadDetails());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_details?.isFavorite != null) {
      _favoriteUserId = AuthScope.read(context).user?.id;
    }
  }

  Future<void> _loadDetails({bool showLoading = false}) async {
    final id = _restaurantId;
    if (id == null) return;
    final generation = ++_loadGeneration;
    if (showLoading) setState(() => _isLoading = true);
    try {
      final details = await _detailsService.getDetails(id, branchId: _branchId);
      if (!mounted || generation != _loadGeneration) return;
      final userId = details.isFavorite == null
          ? null
          : AuthScope.read(context).user?.id;
      setState(() {
        _details = details;
        _isFavorite = details.isFavorite;
        _favoriteUserId = details.isFavorite == null ? null : userId;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted && generation == _loadGeneration) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<RestaurantDetailsDto?> _ensureDetails() async {
    if (_details != null) return _details;
    final id = _restaurantId;
    if (id == null) return null;
    try {
      final details = await _detailsService.getDetails(id, branchId: _branchId);
      if (!mounted) return null;
      final userId = details.isFavorite == null
          ? null
          : AuthScope.read(context).user?.id;
      setState(() {
        _details = details;
        _isFavorite = details.isFavorite;
        _favoriteUserId = details.isFavorite == null ? null : userId;
      });
      return details;
    } catch (_) {
      return null;
    }
  }

  void _moderationChanged() {
    if (!mounted || _switching) return;
    // Never retain the old gallery if the refresh fails after a block or takedown.
    setState(() {
      _reviews = const [];
      _details = _details?.withoutCommunityPhotos();
    });
    unawaited(_loadDetails());
    unawaited(_loadReviews(force: true));
  }

  Future<void> _loadReviews({bool force = false}) async {
    final id = _restaurantId;
    if (_switching ||
        id == null ||
        (!force && _reviewStatus != _ReviewStatus.idle)) {
      return;
    }
    final generation = ++_reviewsGeneration;
    setState(() => _reviewStatus = _ReviewStatus.loading);
    try {
      final reviews = await _reviewService.getReviews(id, branchId: _branchId);
      if (!mounted || generation != _reviewsGeneration) return;
      setState(() {
        _reviews = reviews.where((r) => r.isPublished).toList(growable: false);
        _reviewStatus = _ReviewStatus.ready;
      });
    } catch (_) {
      if (mounted && generation == _reviewsGeneration) {
        setState(() => _reviewStatus = _ReviewStatus.error);
      }
    }
  }

  Future<void> _favorite() async {
    if (_isUpdatingFavorite) return;
    try {
      await AuthenticationGuard.requireAuthentication<void>(
        context,
        _toggleFavorite,
      );
    } catch (_) {
      if (mounted) {
        _message(AppLocalizations.of(context).favoriteUpdateUnavailable);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => _isUpdatingFavorite = true);
    try {
      final userId = AuthScope.read(context).user?.id;
      if (userId == null) {
        throw const AuthenticationRequiredException('Authentication required.');
      }
      var details = await _ensureDetails();
      if (details == null) {
        throw const ApiException('Restaurant details unavailable.');
      }
      if (_favoriteUserId != userId || _isFavorite == null) {
        details = await _detailsService.getDetails(
          details.id,
          branchId: _branchId,
        );
        if (!mounted) return;
        _details = details;
        _isFavorite = details.isFavorite;
        _favoriteUserId = details.isFavorite == null ? null : userId;
      }
      final result = await _detailsService.setFavorite(
        details.id,
        isFavorite: !(_isFavorite ?? false),
      );
      if (!mounted) return;
      setState(() {
        _isFavorite = result.isFavorite;
        _favoriteUserId = userId;
      });
    } on AuthenticationRequiredException {
      _isFavorite = null;
      _favoriteUserId = null;
      rethrow;
    } finally {
      if (mounted) setState(() => _isUpdatingFavorite = false);
    }
  }

  Future<void> _directions() async {
    final unavailable = AppLocalizations.of(context).directionsUnavailable;
    final details = await _ensureDetails();
    if (details == null || !mounted) return _message(unavailable);
    try {
      if (!await _externalActions.openDirections(details) && mounted) {
        _message(unavailable);
      }
    } catch (_) {
      if (mounted) _message(unavailable);
    }
  }

  Future<void> _share(Rect? origin) async {
    final unavailable = AppLocalizations.of(context).shareUnavailable;
    final details = await _ensureDetails();
    if (details == null || !mounted) return _message(unavailable);
    try {
      await _externalActions.shareRestaurant(
        details,
        language: Localizations.localeOf(context).languageCode,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted) _message(unavailable);
    }
  }

  Future<void> _writeReview(_ViewData restaurant) async {
    final id = _restaurantId;
    final branchId = _branchId;
    bool published = false;
    bool hasPhotos = false;
    final name =
        _details?.branch?.title(
          restaurant.name,
          Localizations.localeOf(context).languageCode,
        ) ??
        restaurant.name;
    if (id == null || _switching) return;
    try {
      final created = await AuthenticationGuard.requireAuthentication<bool>(
        context,
        () async {
          if (!mounted || _branchId != branchId) return false;
          return await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: Theme.of(context).colorScheme.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                builder: (_) => CreateRestaurantReviewSheet(
                  restaurantName: name,
                  onSubmitWithPhotos: (stars, comment, photos, allowAi) async {
                    hasPhotos = true;
                    published = await _reviewService.createReviewWithPhotos(
                      allowAiModeration: allowAi,
                      restaurantId: id,
                      branchId: branchId,
                      stars: stars,
                      comment: comment,
                      photos: photos,
                    );
                  },
                  onSubmit: (stars, comment, allowAi) async {
                    hasPhotos = false;
                    published = await _reviewService.createReview(
                      allowAiModeration: allowAi,
                      restaurantId: id,
                      branchId: branchId,
                      stars: stars,
                      comment: comment,
                    );
                  },
                ),
              ) ??
              false;
        },
      );
      if (created == true && mounted && branchId == _branchId && !_switching) {
        await _loadDetails();
        if (!mounted) return;
        unawaited(_loadReviews(force: true));
        final l10n = AppLocalizations.of(context);
        _message(
          !published
              ? l10n.modHeld
              : hasPhotos
              ? l10n.modPhotosHeld
              : l10n.reviewCreatedSuccess,
        );
      }
    } catch (_) {
      if (mounted) _message(AppLocalizations.of(context).reviewSubmitError);
    }
  }

  Future<void> _openMenu(Uri uri) async {
    final unavailable = AppLocalizations.of(context).detailsMenuUnavailable;
    try {
      if (!await _externalActions.openMenu(uri) && mounted) {
        _message(unavailable);
      }
    } catch (_) {
      if (mounted) _message(unavailable);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _loadGeneration++;
    _reviewsGeneration++;
    if (_ownsDetailsService) _detailsService.close();
    ModerationService.revision.removeListener(_moderationChanged);
    if (_ownsReviewService) _reviewService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _details != null
        ? _ViewData.fromDetails(
            _details!,
            Localizations.localeOf(context).languageCode,
            switching: _switching,
          )
        : widget.restaurant == null
        ? null
        : _ViewData.fromRestaurant(widget.restaurant!);
    if (data == null) {
      return _StatusPage(
        loading: _isLoading,
        onRetry: () => _loadDetails(showLoading: true),
      );
    }
    return AbsorbPointer(
      absorbing: _switching,
      child: _DetailsView(
        origin: widget.origin,
        details: _details,
        switching: _switching,
        onSwitch: _switchBranch,
        restaurant: data,
        reviews: _switching ? const [] : _reviews,
        reviewStatus: _reviewStatus,
        isFavorite: _isFavorite ?? false,
        updatingFavorite: _isUpdatingFavorite,
        onFavorite: _favorite,
        onDirections: _directions,
        onShare: _share,
        onWriteReview: () => _writeReview(data),
        onOpenMenu: _openMenu,
        onLoadReviews: _loadReviews,
      ),
    );
  }
}

enum _DetailsTab { thuraya, menu, reviews, photos }

class _DetailsView extends StatefulWidget {
  final RestaurantDetailsDto? details;
  final void Function(int id, {required bool reviewsOpen}) onSwitch;
  final bool switching;

  final CurrentCoordinates? origin;

  const _DetailsView({
    required this.origin,
    required this.details,
    required this.onSwitch,
    required this.switching,
    required this.restaurant,
    required this.reviews,
    required this.reviewStatus,
    required this.isFavorite,
    required this.updatingFavorite,
    required this.onFavorite,
    required this.onDirections,
    required this.onShare,
    required this.onWriteReview,
    required this.onOpenMenu,
    required this.onLoadReviews,
  });

  final _ViewData restaurant;
  final List<RestaurantReview> reviews;
  final _ReviewStatus reviewStatus;
  final bool isFavorite;
  final bool updatingFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onDirections;
  final ValueChanged<Rect?> onShare;
  final VoidCallback onWriteReview;
  final ValueChanged<Uri> onOpenMenu;
  final Future<void> Function({bool force}) onLoadReviews;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: _DetailsTab.values.length,
    vsync: this,
    animationDuration: ThurayaMotion.duration(context, ThurayaMotion.selection),
  )..addListener(_tabChanged);
  final _headerScroll = ScrollController();
  bool _headerCollapsed = false;

  @override
  void initState() {
    super.initState();
    _headerScroll.addListener(_headerScrolled);
  }

  void _headerScrolled() {
    final position = _headerScroll.position;
    final collapsed =
        position.hasContentDimensions &&
        position.maxScrollExtent > 0 &&
        position.extentAfter < 1.0;
    if (collapsed != _headerCollapsed) {
      setState(() => _headerCollapsed = collapsed);
    }
  }

  void _tabChanged() {
    if (_tabs.index == _DetailsTab.reviews.index) {
      unawaited(widget.onLoadReviews());
    }
  }

  void _select(_DetailsTab tab) {
    _tabs.animateTo(
      tab.index,
      duration: ThurayaMotion.duration(context, ThurayaMotion.selection),
      curve: Curves.easeOutCubic,
    );
  }

  void _showPhotos() {
    _select(_DetailsTab.photos);
    if (!_headerScroll.hasClients) return;
    final target = _headerScroll.position.maxScrollExtent;
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    if (duration == Duration.zero) {
      _headerScroll.jumpTo(target);
    } else {
      unawaited(
        _headerScroll.animateTo(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  void dispose() {
    _headerScroll
      ..removeListener(_headerScrolled)
      ..dispose();
    _tabs
      ..removeListener(_tabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.restaurant;
    final l10n = AppLocalizations.of(context);
    final photos = _distinctPhotos([
      ...data.photos,
      for (final review in widget.reviews)
        ...review.photos.map(_PhotoData.fromGuest),
    ]);
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = ((constraints.maxWidth - 680) / 2).clamp(
              AppSpacing.screen,
              double.infinity,
            );
            final scaledTabText = MediaQuery.textScalerOf(context).scale(14);
            final tabHeight = (scaledTabText * 1.2 + 24).clamp(
              48.0,
              double.infinity,
            );
            return NestedScrollView(
              key: const ValueKey('restaurant-details-page'),
              controller: _headerScroll,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: _HeroGallery(
                    data: data,
                    photos: photos,
                    onViewAll: _showPhotos,
                    isFavorite: widget.isFavorite,
                    updatingFavorite: widget.updatingFavorite,
                    onFavorite: widget.onFavorite,
                    onShare: widget.onShare,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _Identity(
                    branchPanel: widget.details?.branch == null
                        ? null
                        : _BranchPanel(
                            origin: widget.origin,
                            details: widget.details!,
                            onSwitch: (id) => widget.onSwitch(
                              id,
                              reviewsOpen:
                                  _tabs.index == _DetailsTab.reviews.index,
                            ),
                            switching: widget.switching,
                          ),
                    data: data,
                    gutter: gutter,
                    showNeighborhood: !_branchAddress(
                      widget.details,
                      l10n.localeName,
                    ).contains(data.neighborhood),
                    onReviews: () => _select(_DetailsTab.reviews),
                    onAward: () => _select(_DetailsTab.thuraya),
                    onDirections: widget.onDirections,
                    onWriteReview: widget.onWriteReview,
                    phone: widget.details?.branch?.phone,
                  ),
                ),
                SliverOverlapAbsorber(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                    context,
                  ),
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabsHeader(
                      // TabBar reserves two pixels below the tabs.
                      extent: tabHeight + 2,
                      child: Material(
                        color: context.colors.background,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: context.colors.panelBorder,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              gutter - AppSpacing.sm,
                              0,
                              gutter - AppSpacing.sm,
                              0,
                            ),
                            child: Row(
                              children: [
                                if (_headerCollapsed || innerBoxIsScrolled)
                                  IconButton(
                                    key: const ValueKey(
                                      'restaurant-details-sticky-back',
                                    ),
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    tooltip: l10n.back,
                                    color: context.colors.primary,
                                    icon: const BackButtonIcon(),
                                  ),
                                Expanded(
                                  child: TabBar(
                                    controller: _tabs,
                                    isScrollable: true,
                                    tabAlignment: TabAlignment.start,
                                    dividerColor: Colors.transparent,
                                    splashBorderRadius: BorderRadius.circular(
                                      12,
                                    ),
                                    overlayColor:
                                        WidgetStateProperty.resolveWith((
                                          states,
                                        ) {
                                          if (states.contains(
                                            WidgetState.focused,
                                          )) {
                                            return context.colors.primary
                                                .withValues(alpha: .15);
                                          }
                                          return context.colors.primary
                                              .withValues(alpha: .04);
                                        }),
                                    labelPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                    labelColor: context.colors.primary,
                                    unselectedLabelColor:
                                        context.colors.textSecondary,
                                    labelStyle: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                    unselectedLabelStyle: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      height: 1.2,
                                    ),
                                    indicatorSize: TabBarIndicatorSize.label,
                                    indicator: UnderlineTabIndicator(
                                      borderSide: BorderSide(
                                        color: context.colors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    tabs: [
                                      for (final (id, label) in [
                                        (
                                          'restaurant-details-thuraya-tab',
                                          l10n.detailsThurayaTab,
                                        ),
                                        (
                                          'restaurant-details-menu-tab',
                                          l10n.detailsMenuTab,
                                        ),
                                        (
                                          'restaurant-details-reviews',
                                          l10n.reviewsTitle,
                                        ),
                                        (
                                          'restaurant-details-photos-tab',
                                          l10n.photos,
                                        ),
                                      ])
                                        Tab(
                                          key: ValueKey(id),
                                          height: tabHeight,
                                          child: Text(label, maxLines: 1),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                controller: _tabs,
                children: [
                  _ThurayaSection(
                    data: data,
                    gutter: gutter,
                    details: widget.details,
                  ),
                  _Menu(
                    content: data.content,
                    gutter: gutter,
                    onOpenMenu: widget.onOpenMenu,
                  ),
                  if (widget.switching)
                    const Center(child: CircularProgressIndicator())
                  else
                    _Reviews(
                      branchId: widget.details?.branch?.id,
                      data: data,
                      gutter: gutter,
                      reviews: widget.reviews,
                      status: widget.reviewStatus,
                      onRetry: () => widget.onLoadReviews(force: true),
                      onWriteReview: widget.onWriteReview,
                    ),
                  _Photos(
                    photos: photos,
                    gutter: gutter,
                    branchId: widget.details?.branch?.id,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  const _TabsHeader({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(covariant _TabsHeader oldDelegate) =>
      extent != oldDelegate.extent || child != oldDelegate.child;
}

/// Name, Star, one line of facts, one rating line and the two actions.
class _Identity extends StatelessWidget {
  final Widget? branchPanel;
  const _Identity({
    this.branchPanel,
    required this.data,
    required this.gutter,
    required this.showNeighborhood,
    required this.onReviews,
    required this.onAward,
    required this.onDirections,
    required this.onWriteReview,
    this.phone,
  });

  final _ViewData data;
  final double gutter;

  /// The current branch's phone; the Call action shows only with one.
  final String? phone;

  /// False when the branch address below already names the neighbourhood.
  final bool showNeighborhood;
  final VoidCallback onReviews;
  final VoidCallback onAward;
  final VoidCallback onDirections;
  final VoidCallback onWriteReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final facts = [
      if (data.categories.isNotEmpty) data.categories.join(rtl ? '، ' : ', '),
      // Keep the dollar signs left-to-right inside Arabic text.
      if (data.price.isNotEmpty)
        data.price.startsWith(r'$') ? '\u2066${data.price}\u2069' : data.price,
      if (showNeighborhood && data.neighborhood.isNotEmpty) data.neighborhood,
    ].join(' · ');
    final phone = this.phone?.trim() ?? '';
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        gutter,
        data.hasStar ? AppSpacing.xs : AppSpacing.md,
        gutter,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.hasStar)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _IdentityLink(
                key: const ValueKey('restaurant-details-thuraya-star'),
                onTap: onAward,
                tooltip: l10n.thurayaStar,
                // Centred so the 48 px tap area doesn't stretch the badge
                // down onto the name.
                child: const Center(
                  widthFactor: 1,
                  child: ThurayaStarBadge(
                    hasThurayaStar: true,
                    size: 24,
                    variant: ThurayaStarBadgeVariant.full,
                  ),
                ),
              ),
            ),
          if (data.hasStar) const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(data.name, style: context.styles.titleScreen),
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              facts,
              style: context.styles.supporting.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (data.reviewCount > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _IdentityLink(
                onTap: onReviews,
                tooltip: l10n.openRestaurantReviews,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (data.userRating case final rating?) ...[
                      Icon(
                        Icons.star_rounded,
                        size: 20,
                        color: colors.ratingAccent,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        rating.toStringAsFixed(1),
                        textDirection: TextDirection.ltr,
                        style: context.styles.supportingStrong.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        l10n.detailsReviewCount(data.reviewCount),
                        style: context.styles.supporting.copyWith(
                          color: colors.textSecondary,
                          decoration: TextDecoration.underline,
                          decorationColor: colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: AppSpacing.sm),
          const SizedBox(height: AppSpacing.xs),
          _IdentityActions(
            actions: [
              if (data.hasDirections)
                (
                  key: const ValueKey('restaurant-details-directions'),
                  icon: Icons.directions_outlined,
                  label: l10n.directions,
                  onPressed: onDirections,
                ),
              if (phone.isNotEmpty)
                (
                  key: const ValueKey('restaurant-details-call'),
                  icon: Icons.phone_outlined,
                  label: l10n.call,
                  onPressed: () =>
                      _openContact(context, Uri(scheme: 'tel', path: phone)),
                ),
              (
                key: const ValueKey('restaurant-write-review'),
                icon: Icons.rate_review_outlined,
                // Short, so three tiles fit one line on a phone.
                label: l10n.detailsWriteReviewAction,
                onPressed: onWriteReview,
              ),
            ],
          ),
          if (branchPanel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            branchPanel!,
          ],
        ],
      ),
    );
  }
}

typedef _ActionData = ({
  Key key,
  IconData icon,
  String label,
  VoidCallback onPressed,
});

/// The header actions: equal tiles side by side, or full-width buttons one
/// above the other when a label would not fit its tile on one line (large
/// text), so no word is ever broken.
class _IdentityActions extends StatelessWidget {
  const _IdentityActions({required this.actions});

  final List<_ActionData> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = _IdentityAction.labelStyle(context);
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      final gaps = AppSpacing.xs * (actions.length - 1);
      final room =
          (constraints.maxWidth - gaps) / actions.length -
          _IdentityAction.tilePadding * 2;
      final fits = actions.every((action) {
        final painter = TextPainter(
          text: TextSpan(text: action.label, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width <= room;
      });
      if (!fits) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpacing.xs),
              _IdentityAction(action: action, stacked: true),
            ],
          ],
        );
      }
      // Equal heights for every tile.
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(child: _IdentityAction(action: action)),
            ],
          ],
        ),
      );
    },
  );
}

/// A secondary (tinted) action: a tile with the icon above the label, or a
/// full-width button when stacked. All header actions share it so none
/// looks more important than the others.
class _IdentityAction extends StatelessWidget {
  _IdentityAction({required this.action, this.stacked = false})
    : super(key: action.key);

  final _ActionData action;
  final bool stacked;

  static const double tilePadding = AppSpacing.xs;

  static TextStyle labelStyle(BuildContext context) =>
      context.styles.supportingStrong.copyWith(fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final style = ThurayaButtonStyles.secondary(context).copyWith(
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.symmetric(
          horizontal: stacked ? AppSpacing.md : tilePadding,
          vertical: AppSpacing.xs,
        ),
      ),
      textStyle: WidgetStatePropertyAll(labelStyle(context)),
    );
    if (stacked) {
      return FilledButton.icon(
        onPressed: action.onPressed,
        style: style,
        icon: Icon(action.icon, size: 22),
        label: Text(action.label),
      );
    }
    return FilledButton(
      onPressed: action.onPressed,
      style: style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(action.icon, size: 22),
          const SizedBox(height: AppSpacing.xxs),
          Text(action.label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _IdentityLink extends StatelessWidget {
  const _IdentityLink({
    super.key,
    required this.child,
    required this.onTap,
    required this.tooltip,
  });

  final Widget child;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    excludeFromSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: child,
        ),
      ),
    ),
  );
}

class _StatusPage extends StatelessWidget {
  const _StatusPage({required this.loading, required this.onRetry});

  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leading: const BackButton(key: ValueKey('restaurant-details-back')),
        backgroundColor: context.colors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: loading
          ? Semantics(
              container: true,
              liveRegion: true,
              label: l10n.loadingRestaurantDetails,
              child: LayoutBuilder(
                key: const ValueKey('restaurant-details-loading'),
                builder: (context, constraints) {
                  final inset = constraints.maxWidth > _HeroGallery.insetWidth;
                  final width = inset
                      ? math.min(
                          constraints.maxWidth - AppSpacing.screen * 2,
                          720.0,
                        )
                      : constraints.maxWidth;
                  final gutter = ((constraints.maxWidth - 680) / 2).clamp(
                    AppSpacing.screen,
                    double.infinity,
                  );
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: _SkeletonBlock(
                            width: width,
                            height: _HeroGallery.heightFor(
                              width,
                              MediaQuery.sizeOf(context).height,
                              1,
                            ),
                            radius: inset ? AppRadius.lg : 0,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            gutter,
                            AppSpacing.md,
                            gutter,
                            AppSpacing.md,
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FractionallySizedBox(
                                widthFactor: .62,
                                child: _SkeletonBlock(height: 30),
                              ),
                              SizedBox(height: AppSpacing.sm),
                              FractionallySizedBox(
                                widthFactor: .48,
                                child: _SkeletonBlock(height: 16),
                              ),
                              SizedBox(height: AppSpacing.md),
                              FractionallySizedBox(
                                widthFactor: .34,
                                child: _SkeletonBlock(height: 18),
                              ),
                              SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SkeletonBlock(
                                      height: AppSizes.buttonHeight,
                                      radius: AppRadius.md,
                                    ),
                                  ),
                                  SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _SkeletonBlock(
                                      height: AppSizes.buttonHeight,
                                      radius: AppRadius.md,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          : Center(
              child: _SectionMessage(
                key: const ValueKey('restaurant-details-error'),
                icon: Icons.cloud_off_outlined,
                title: l10n.restaurantDetailsUnavailable,
                action: TextButton(
                  key: const ValueKey('restaurant-details-retry'),
                  onPressed: onRetry,
                  child: Text(l10n.retry),
                ),
              ),
            ),
    );
  }
}

class _ViewData {
  const _ViewData({
    required this.id,
    required this.name,
    required this.description,
    required this.categories,
    required this.neighborhood,
    required this.price,
    required this.hasDirections,
    required this.photos,
    required this.userRating,
    required this.reviewCount,
    required this.hasStar,
    this.content,
  });

  factory _ViewData.fromDetails(
    RestaurantDetailsDto value,
    String language, {
    bool switching = false,
  }) {
    final directions = Uri.tryParse(value.googleMapsUrl.trim());
    final content = value.content;
    return _ViewData(
      id: value.id,
      name: value.localizedName(language).trim(),
      description:
          _localizedContent(
            language,
            content?.overview,
            content?.overviewArabic,
          ) ??
          value.localizedDescription(language).trim(),
      categories: value.categories
          .map((item) => item.name.trim())
          .where((item) => item.isNotEmpty)
          .map(
            (item) => language == 'ar'
                ? ChooseRestaurantArabicLabels.categoryName(item)
                : item,
          )
          .toSet()
          .toList(growable: false),
      neighborhood: value.localizedNeighborhood(language).trim(),
      price: value.priceLevelId >= 1 && value.priceLevelId <= 4
          ? List.filled(value.priceLevelId, r'$').join()
          : value.priceLevelName?.trim() ?? '',
      hasDirections:
          directions != null && directions.hasScheme ||
          value.latitude.abs() <= 90 &&
              value.longitude.abs() <= 180 &&
              (value.latitude != 0 || value.longitude != 0),
      photos: _distinctPhotos([
        for (final item in orderedRestaurantPhotos(value.photos))
          _PhotoData(
            item.url,
            item.caption,
            isOfficial: item.source == 'thuraya',
          ),
        for (final dish in content?.dishes ?? const <RestaurantDishDto>[])
          ...dish.photos.map(_PhotoData.fromMedia),
        if (!switching) ...value.communityPhotos.map(_PhotoData.fromGuest),
      ]),
      userRating: !switching && value.reviewSummary.reviewCount > 0
          ? value.reviewSummary.userRatingAverage?.clamp(0, 5)
          : null,
      reviewCount: switching ? 0 : value.reviewSummary.reviewCount,
      hasStar: value.hasThurayaStar,
      content: content,
    );
  }

  factory _ViewData.fromRestaurant(Restaurant value) {
    final photos = <String>[value.coverImage, ...value.galleryImages]
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .map((url) => _PhotoData(url, null))
        .toList(growable: false);
    return _ViewData(
      id: value.id,
      name: value.name.trim(),
      description: value.description.trim(),
      categories: value.category.trim().isEmpty
          ? const []
          : [value.category.trim()],
      neighborhood: value.neighborhood.trim(),
      price: value.priceLevel.trim(),
      hasDirections: value.id > 0,
      photos: photos,
      userRating: value.rating > 0 && value.reviewCount > 0
          ? value.rating
          : null,
      reviewCount: value.reviewCount,
      hasStar: value.hasThurayaStar,
    );
  }

  final int id;
  final String name;
  final String description;
  final List<String> categories;
  final String neighborhood;
  final String price;
  final bool hasDirections;
  final List<_PhotoData> photos;
  final double? userRating;
  final int reviewCount;
  final bool hasStar;
  final RestaurantEditorialDto? content;
}

class _PhotoData {
  _PhotoData(
    String url,
    String? caption, {
    this.isOfficial = false,
    this.isGuest = false,
    this.reviewId,
    this.photoId,
  }) : url = url.trim(),
       caption = caption?.trim().isNotEmpty == true ? caption!.trim() : null;

  factory _PhotoData.fromMedia(RestaurantMediaDto value) =>
      _PhotoData(value.url, value.caption, isOfficial: value.isOfficial);

  /// A photo from a guest's review. The Terms promise these never pass as
  /// official venue photos, so the gallery labels them.
  factory _PhotoData.fromGuest(RestaurantMediaDto value) => _PhotoData(
    value.url,
    value.caption,
    isOfficial: value.isOfficial,
    isGuest: !value.isOfficial,
    reviewId: value.reviewId,
    photoId: value.photoId,
  );

  final String url;
  final String? caption;
  final bool isOfficial;
  final bool isGuest;
  final int? reviewId;
  final int? photoId;
}

List<_PhotoData> _distinctPhotos(Iterable<_PhotoData> photos) {
  final urls = <String>{};
  return [
    for (final official in [true, false])
      for (final photo in photos)
        if (photo.isOfficial == official &&
            photo.url.isNotEmpty &&
            urls.add(photo.url))
          photo,
  ];
}

String? _localizedContent(String language, String? english, String? arabic) {
  final values = language == 'ar' ? [arabic, english] : [english, arabic];
  return values
      .map((value) => value?.trim())
      .whereType<String>()
      .where((value) => value.isNotEmpty)
      .firstOrNull;
}

String _rating(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

final _letter = RegExp(r'\p{L}', unicode: true);
final _rtlLetter = RegExp(r'[\u0590-\u08ff\ufb1d-\ufdff\ufe70-\ufeff]');

TextDirection _contentDirection(BuildContext context, String text) {
  final letter = _letter.stringMatch(text);
  if (letter == null) return Directionality.of(context);
  return _rtlLetter.hasMatch(letter) ? TextDirection.rtl : TextDirection.ltr;
}

TextAlign _pageTextAlignment(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? TextAlign.right
    : TextAlign.left;
