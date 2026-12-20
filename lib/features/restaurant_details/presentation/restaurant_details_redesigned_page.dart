import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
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
                  onSubmitWithPhotos: (stars, comment, photos) =>
                      _reviewService.createReviewWithPhotos(
                        restaurantId: id,
                        branchId: branchId,
                        stars: stars,
                        comment: comment,
                        photos: photos,
                      ),
                  onSubmit: (stars, comment) async {
                    await _reviewService.createReview(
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
        _message(AppLocalizations.of(context).reviewCreatedSuccess);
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
        ...review.photos.map(_PhotoData.fromMedia),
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
                    onReviews: () => _select(_DetailsTab.reviews),
                    onAward: () => _select(_DetailsTab.thuraya),
                    onDirections: widget.onDirections,
                    onWriteReview: widget.onWriteReview,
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

class _Identity extends StatelessWidget {
  final Widget? branchPanel;
  const _Identity({
    this.branchPanel,
    required this.data,
    required this.gutter,
    required this.onReviews,
    required this.onAward,
    required this.onDirections,
    required this.onWriteReview,
  });

  final _ViewData data;
  final double gutter;
  final VoidCallback onReviews;
  final VoidCallback onAward;
  final VoidCallback onDirections;
  final VoidCallback onWriteReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AppSpacing.md,
        gutter,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              data.name,
              style: context.styles.detailsTitle.copyWith(
                fontSize: MediaQuery.sizeOf(context).width < 400 ? 28 : 32,
                height: 1.1,
              ),
            ),
          ),
          if (data.categories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              data.categories.join(
                Directionality.of(context) == TextDirection.rtl ? '، ' : ', ',
              ),
              style: context.styles.detailsMetadata,
            ),
          ],
          ?branchPanel,
          if (data.neighborhood.isNotEmpty || data.price.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xxs,
              children: [
                if (data.neighborhood.isNotEmpty)
                  _IconText(Icons.location_on_outlined, data.neighborhood),
                if (data.price.isNotEmpty)
                  _IconText(
                    Icons.payments_outlined,
                    data.price,
                    ltr: data.price.startsWith(r'$'),
                  ),
              ],
            ),
          ],
          if (data.reviewCount > 0 || data.hasStar) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (data.reviewCount > 0)
                  _IdentityLink(
                    onTap: onReviews,
                    tooltip: l10n.openRestaurantReviews,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (data.userRating case final rating?) ...[
                          Icon(
                            Icons.star_rounded,
                            size: 20,
                            color: context.colors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            _rating(rating),
                            style: context.styles.rating.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Flexible(
                          child: Text(
                            l10n.detailsReviewCount(data.reviewCount),
                            style: context.styles.detailsCaption.copyWith(
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (data.hasStar)
                  _IdentityLink(
                    key: const ValueKey('restaurant-details-thuraya-star'),
                    onTap: onAward,
                    tooltip: l10n.thurayaStar,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _AwardMark(size: 22),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            l10n.thurayaStar,
                            style: context.styles.rating.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (data.hasDirections)
                FilledButton.tonalIcon(
                  key: const ValueKey('restaurant-details-directions'),
                  onPressed: onDirections,
                  icon: const Icon(Icons.directions_outlined, size: 20),
                  label: Text(l10n.directions),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.colors.selection,
                    foregroundColor: context.colors.primary,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              OutlinedButton.icon(
                key: const ValueKey('restaurant-write-review'),
                onPressed: onWriteReview,
                icon: const Icon(Icons.rate_review_outlined, size: 20),
                label: Text(l10n.writeYourReview),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: context.colors.panelBorder),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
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

class _IconText extends StatelessWidget {
  const _IconText(this.icon, this.text, {this.ltr = false});

  final IconData icon;
  final String text;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: context.colors.textSecondary),
      const SizedBox(width: AppSpacing.xxs),
      Flexible(
        child: Text(
          text,
          textDirection: ltr ? TextDirection.ltr : null,
          style: context.styles.detailsCaption.copyWith(fontSize: 14),
        ),
      ),
    ],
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
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: l10n.loadingRestaurantDetails,
                    child: const Column(
                      key: ValueKey('restaurant-details-loading'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBlock(height: 230, radius: 20),
                        SizedBox(height: AppSpacing.lg),
                        FractionallySizedBox(
                          widthFactor: .62,
                          child: _SkeletonBlock(height: 27),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        FractionallySizedBox(
                          widthFactor: .44,
                          child: _SkeletonBlock(height: 16),
                        ),
                        SizedBox(height: AppSpacing.lg),
                        _SkeletonBlock(height: 48),
                        SizedBox(height: AppSpacing.xl),
                        FractionallySizedBox(
                          widthFactor: .35,
                          child: _SkeletonBlock(height: 24),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        _SkeletonBlock(height: 15),
                        SizedBox(height: AppSpacing.xs),
                        FractionallySizedBox(
                          widthFactor: .86,
                          child: _SkeletonBlock(height: 15),
                        ),
                      ],
                    ),
                  ),
                ),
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
    required this.thurayaRating,
    required this.thurayaEvaluations,
    this.editorial,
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
        if (!switching) ...value.communityPhotos.map(_PhotoData.fromMedia),
      ]),
      userRating: !switching && value.reviewSummary.reviewCount > 0
          ? value.reviewSummary.userRatingAverage?.clamp(0, 5)
          : null,
      reviewCount: switching ? 0 : value.reviewSummary.reviewCount,
      hasStar: value.hasThurayaStar,
      thurayaRating: value.reviewSummary.adminRatingCount > 0
          ? value.reviewSummary.adminRatingAverage?.clamp(0, 5)
          : null,
      thurayaEvaluations: value.adminRatings,
      editorial: value.thurayaReviewSummary,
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
      thurayaRating: value.thurayaRating,
      thurayaEvaluations: const [],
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
  final double? thurayaRating;
  final List<AdminRestaurantRatingDto> thurayaEvaluations;
  final ThurayaReviewSummaryDto? editorial;
  final RestaurantEditorialDto? content;
}

class _PhotoData {
  _PhotoData(String url, String? caption, {this.isOfficial = false})
    : url = url.trim(),
      caption = caption?.trim().isNotEmpty == true ? caption!.trim() : null;

  factory _PhotoData.fromMedia(RestaurantMediaDto value) =>
      _PhotoData(value.url, value.caption, isOfficial: value.isOfficial);

  final String url;
  final String? caption;
  final bool isOfficial;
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
