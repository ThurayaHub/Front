part of 'restaurant_details_redesigned_page.dart';

/// The swipeable photo at the top of the details page.
///
/// Full width on phones, below the status bar. The first [maxPages] photos
/// page with dots; the count opens the Photos tab and a tap opens the viewer.
class _HeroGallery extends StatefulWidget {
  const _HeroGallery({
    required this.data,
    required this.photos,
    required this.onViewAll,
    required this.isFavorite,
    required this.updatingFavorite,
    required this.onFavorite,
    required this.onShare,
  });

  static const maxPages = 5;

  /// Wider than this, the photo keeps a gutter and rounded corners.
  static const insetWidth = 600.0;

  final _ViewData data;
  final List<_PhotoData> photos;
  final VoidCallback onViewAll;
  final bool isFavorite;
  final bool updatingFavorite;
  final VoidCallback onFavorite;
  final ValueChanged<Rect?> onShare;

  /// The photo's height for a page [width] wide on a screen [screenHeight]
  /// tall. Shared with the loading placeholder so both line up.
  static double heightFor(double width, double screenHeight, int count) {
    final limit = (screenHeight * .42).clamp(200.0, 360.0);
    if (count == 0) return 200.0.clamp(0, limit);
    return (width / 1.6).clamp(200.0, limit);
  }

  @override
  State<_HeroGallery> createState() => _HeroGalleryState();
}

class _HeroGalleryState extends State<_HeroGallery> {
  final _pages = PageController();
  int _current = 0;

  @override
  void didUpdateWidget(_HeroGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A branch switch can bring fewer photos.
    final last = math.max(0, _pageCount - 1);
    if (_current > last) {
      _current = last;
      if (_pages.hasClients) _pages.jumpToPage(last);
    }
  }

  int get _pageCount => math.min(widget.photos.length, _HeroGallery.maxPages);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = _pageCount;
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = constraints.maxWidth > _HeroGallery.insetWidth;
        final width = inset
            ? math.min(constraints.maxWidth - AppSpacing.screen * 2, 720.0)
            : constraints.maxWidth;
        final height = _HeroGallery.heightFor(
          width,
          MediaQuery.sizeOf(context).height,
          count,
        );
        final photo = SizedBox(
          key: const ValueKey('restaurant-details-hero-image'),
          height: height,
          child: count == 0
              ? _PhotoPlaceholder(branded: true, label: l10n.noPhotosAvailable)
              : PageView.builder(
                  controller: _pages,
                  itemCount: count,
                  // Builds the next photo early so a swipe never shows a gap.
                  allowImplicitScrolling: true,
                  onPageChanged: (index) => setState(() => _current = index),
                  itemBuilder: (context, index) => _page(context, index),
                ),
        );
        return Center(
          child: Padding(
            padding: inset
                ? const EdgeInsets.only(top: AppSpacing.xs)
                : EdgeInsets.zero,
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (inset)
                    ClipRRect(borderRadius: AppRadius.lgAll, child: photo)
                  else
                    photo,
                  // Keeps the white dots and count readable on bright photos.
                  if (count > 0)
                    const PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: 0,
                      height: 72,
                      child: IgnorePointer(child: _BottomShade()),
                    ),
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    start: AppSpacing.sm,
                    child: _PhotoControl(
                      key: const ValueKey('restaurant-details-back'),
                      label: l10n.back,
                      onPressed: () => Navigator.of(context).pop(),
                      child: const BackButtonIcon(),
                    ),
                  ),
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    end: AppSpacing.sm,
                    child: _actions(context),
                  ),
                  if (count > 1)
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: AppSpacing.sm + 14,
                      child: _PageDots(count: count, current: _current),
                    ),
                  // Physical left in both directions: official photos carry
                  // a watermark in the lower-right corner.
                  if (count > 0)
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.xs,
                      child: _HeroPhotoCount(
                        current: _current,
                        total: widget.photos.length,
                        onPressed: widget.onViewAll,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PhotoControl(
          key: const ValueKey('restaurant-details-favorite'),
          label: widget.isFavorite
              ? l10n.removeFromFavorites
              : l10n.addToFavorites,
          onPressed: widget.updatingFavorite ? null : widget.onFavorite,
          isSelected: widget.isFavorite,
          child: widget.updatingFavorite
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : AnimatedSwitcher(
                  duration: ThurayaMotion.duration(
                    context,
                    ThurayaMotion.feedback,
                  ),
                  child: Icon(
                    widget.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(widget.isFavorite),
                    color: widget.isFavorite ? context.colors.primary : null,
                  ),
                ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Builder(
          builder: (buttonContext) => _PhotoControl(
            key: const ValueKey('restaurant-details-share'),
            label: l10n.share,
            onPressed: () {
              final box = buttonContext.findRenderObject() as RenderBox;
              widget.onShare(box.localToGlobal(Offset.zero) & box.size);
            },
            child: const Icon(Icons.ios_share_rounded),
          ),
        ),
      ],
    );
  }

  Widget _page(BuildContext context, int index) {
    final photos = widget.photos;
    final image = _DetailPhoto(
      photo: photos[index],
      decodeForLayout: true,
      brandedFallback: index == 0,
    );
    return _OpenPhoto(
      key: ValueKey('restaurant-details-preview-$index'),
      photo: photos[index],
      index: index,
      total: photos.length,
      onTap: () => _openViewer(context, photos, index),
      child: index == 0
          ? RestaurantCoverHero(restaurantId: widget.data.id, child: image)
          : image,
    );
  }
}

class _BottomShade extends StatelessWidget {
  const _BottomShade();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.light.textPrimary.withValues(alpha: 0),
          AppColors.light.textPrimary.withValues(alpha: .32),
        ],
      ),
    ),
  );
}

/// Which hero photo is showing. Decorative: the count and each photo's
/// label already say the position.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < count; index++)
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: index == current ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                // On a photo in both themes, so always white.
                color: AppColors.light.surfaceRaised.withValues(
                  alpha: index == current ? 1 : .6,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}

/// "1 / 8" on the photo. Opens the Photos tab.
class _HeroPhotoCount extends StatelessWidget {
  const _HeroPhotoCount({
    required this.current,
    required this.total,
    required this.onPressed,
  });

  final int current;
  final int total;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      button: true,
      label:
          '${l10n.detailsViewAllPhotos}. '
          '${l10n.photoPosition(current + 1, total)}',
      excludeSemantics: true,
      child: Material(
        key: const ValueKey('restaurant-details-view-all-photos'),
        color: colors.surfaceRaised,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 32,
              minWidth: AppSizes.minTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 16,
                    color: colors.textPrimary,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    '${current + 1} / $total',
                    textDirection: TextDirection.ltr,
                    style: context.styles.supportingStrong.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoControl extends StatelessWidget {
  const _PhotoControl({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
    this.isSelected,
    this.onDark = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget child;
  final bool? isSelected;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (!onDark) {
      return Semantics(
        selected: isSelected,
        child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          style: ThurayaButtonStyles.iconCircle(context),
          iconSize: 22,
          icon: child,
        ),
      );
    }
    // The full-screen viewer, dark in both themes.
    return Material(
      color: _ViewerColors.control,
      type: MaterialType.circle,
      child: Semantics(
        selected: isSelected,
        child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(
            width: AppSizes.iconButton,
            height: AppSizes.iconButton,
          ),
          color: _ViewerColors.ink,
          disabledColor: _ViewerColors.inkDisabled,
          iconSize: 22,
          icon: child,
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.branded = false, this.label});

  final bool branded;
  final String? label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: branded ? context.colors.photoFallback : context.colors.panel,
    child: Center(
      child: Semantics(
        label: label,
        image: true,
        child: branded
            ? const ThurayaLogo(width: 49, height: 57, semanticLabel: null)
            : Icon(
                Icons.image_outlined,
                color: context.colors.textSecondary,
                size: 29,
              ),
      ),
    ),
  );
}

class _DetailPhoto extends StatelessWidget {
  const _DetailPhoto({
    required this.photo,
    this.fit = BoxFit.cover,
    this.decodeForLayout = false,
    this.brandedFallback = false,
    this.loading,
  });

  final _PhotoData photo;
  final BoxFit fit;
  final bool decodeForLayout;
  final bool brandedFallback;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final fallback = _PhotoPlaceholder(branded: brandedFallback);
    // Official files carry a watermark in the lower-right corner of the image.
    final alignment = photo.isOfficial && fit == BoxFit.cover
        ? Alignment.bottomRight
        : Alignment.center;
    if (photo.url.startsWith('assets/')) {
      return Image.asset(
        photo.url,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        alignment: alignment,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => RestaurantImage(
        source: photo.url,
        fallback: fallback,
        loading: loading ?? ColoredBox(color: context.colors.panel),
        fit: fit,
        alignment: alignment,
        // On Web, an uploads host may serve public images without CORS headers.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        cacheWidth: decodeForLayout && constraints.hasBoundedWidth
            // A cropped landscape photo is drawn wider than its tile.
            ? (math.max(
                        constraints.maxWidth,
                        fit == BoxFit.cover && constraints.hasBoundedHeight
                            ? constraints.maxHeight * 1.5
                            : 0,
                      ) *
                      MediaQuery.devicePixelRatioOf(context))
                  .round()
                  .clamp(1, 1800)
            : null,
      ),
    );
  }
}

class _OpenPhoto extends StatelessWidget {
  const _OpenPhoto({
    super.key,
    required this.photo,
    required this.index,
    required this.total,
    required this.onTap,
    required this.child,
  });

  final _PhotoData photo;
  final int index;
  final int total;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = AppLocalizations.of(
      context,
    ).photoPosition(index + 1, total);
    return Semantics(
      button: true,
      label: photo.caption == null ? position : '$position. ${photo.caption}',
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(child: child),
      ),
    );
  }
}

class _PhotoCount extends StatelessWidget {
  const _PhotoCount({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.photo_library_outlined, color: _ViewerColors.ink, size: 16),
        const SizedBox(width: AppSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${current + 1} / $total',
            style: context.styles.supportingStrong.copyWith(
              color: _ViewerColors.ink,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      label: l10n.photoPosition(current + 1, total),
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

void _openViewer(BuildContext context, List<_PhotoData> photos, int initial) {
  final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (_, _, _) => _PhotoViewer(photos: photos, initial: initial),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial});

  final List<_PhotoData> photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _current = widget.initial;
  int? _dragStart;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _drag(double delta) {
    _dragStart ??= _current;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final position = _controller.position;
    position.jumpTo(
      (position.pixels + (rtl ? delta : -delta)).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  void _endDrag(int direction) {
    final start = _dragStart;
    if (start == null) return;
    _dragStart = null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _goTo(
      (start + (rtl ? direction : -direction)).clamp(
        0,
        widget.photos.length - 1,
      ),
    );
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.photos.length) return;
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    if (duration == Duration.zero) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: duration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photo = widget.photos[_current];
    return Scaffold(
      key: const ValueKey('restaurant-photo-viewer'),
      backgroundColor: _ViewerColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PhotoControl(
                    label: MaterialLocalizations.of(context).closeButtonLabel,
                    onPressed: () => Navigator.of(context).pop(),
                    onDark: true,
                    child: const Icon(Icons.close_rounded),
                  ),
                  _PhotoCount(current: _current, total: widget.photos.length),
                  if (photo.isGuest &&
                      photo.reviewId != null &&
                      photo.photoId != null)
                    ModerationMenu(
                      key: ValueKey(photo.photoId),
                      reviewId: photo.reviewId!,
                      photoId: photo.photoId,
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.photos.length,
                // InteractiveViewer handles both pinches and unzoomed swipes.
                physics: const NeverScrollableScrollPhysics(),
                pageSnapping: false,
                onPageChanged: (index) => setState(() => _current = index),
                itemBuilder: (context, index) => _ZoomablePhoto(
                  photo: widget.photos[index],
                  active: _current == index,
                  onDrag: _drag,
                  onDragEnd: _endDrag,
                ),
              ),
            ),
            if (photo.isGuest)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: _GuestPhotoLabel(key: ValueKey('guest-$_current')),
              ),
            if (photo.caption != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  photo.caption!,
                  textAlign: TextAlign.center,
                  textDirection: _contentDirection(context, photo.caption!),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.styles.body.copyWith(color: _ViewerColors.ink),
                ),
              ),
            if (widget.photos.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PhotoControl(
                      label: l10n.detailsPreviousPhoto,
                      onPressed: _current == 0
                          ? null
                          : () => _goTo(_current - 1),
                      onDark: true,
                      child: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _PhotoControl(
                      label: l10n.detailsNextPhoto,
                      onPressed: _current + 1 == widget.photos.length
                          ? null
                          : () => _goTo(_current + 1),
                      onDark: true,
                      child: const Icon(Icons.arrow_forward_rounded),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({
    required this.photo,
    required this.active,
    required this.onDrag,
    required this.onDragEnd,
  });

  final _PhotoData photo;
  final bool active;
  final ValueChanged<double> onDrag;

  /// Receives the physical swipe direction, or 0 when the photo should settle.
  final ValueChanged<int> onDragEnd;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();
  bool _zoomed = false;
  bool _canSwipe = false;
  Offset _drag = Offset.zero;

  @override
  void didUpdateWidget(covariant _ZoomablePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active && _zoomed) {
      _transform.value = Matrix4.identity();
      _zoomed = false;
    }
  }

  void _startInteraction(ScaleStartDetails details) {
    _canSwipe = !_zoomed && details.pointerCount == 1;
    _drag = Offset.zero;
  }

  void _updateInteraction(ScaleUpdateDetails details) {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
    if (_canSwipe && (zoomed || details.pointerCount != 1)) {
      _canSwipe = false;
      widget.onDragEnd(0);
    }
    if (_canSwipe) {
      _drag += details.focalPointDelta;
      widget.onDrag(details.focalPointDelta.dx);
    }
  }

  void _endInteraction(ScaleEndDetails details) {
    if (!_canSwipe) return;
    _canSwipe = false;
    final horizontal = _drag.dx.abs() > _drag.dy.abs() * 1.4;
    final fling = details.velocity.pixelsPerSecond.dx * _drag.dx.sign > 500;
    widget.onDragEnd(
      horizontal && (_drag.dx.abs() >= 48 || fling) ? _drag.dx.sign.toInt() : 0,
    );
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _transform,
    panEnabled: _zoomed,
    maxScale: 4,
    onInteractionStart: _startInteraction,
    onInteractionUpdate: _updateInteraction,
    onInteractionEnd: _endInteraction,
    child: _DetailPhoto(
      photo: widget.photo,
      fit: BoxFit.contain,
      loading: Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _ViewerColors.ink,
          ),
        ),
      ),
    ),
  );
}

/// The viewer stays dark in both themes so photos read the same way.
abstract final class _ViewerColors {
  static Color get canvas => AppColors.light.textPrimary;
  static Color get ink => AppColors.light.surfaceRaised;
  static Color get inkDisabled => ink.withValues(alpha: .38);
  static Color get control => ink.withValues(alpha: .14);
}

/// Says a photo came from a guest's review, never from the venue.
class _GuestPhotoLabel extends StatelessWidget {
  const _GuestPhotoLabel({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: _ViewerColors.control,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_outline_rounded,
            size: 16,
            color: _ViewerColors.ink,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              AppLocalizations.of(context).detailsGuestPhoto,
              style: context.styles.supportingStrong.copyWith(
                color: _ViewerColors.ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
