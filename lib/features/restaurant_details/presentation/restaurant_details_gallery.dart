part of 'restaurant_details_redesigned_page.dart';

class _HeroGallery extends StatelessWidget {
  const _HeroGallery({
    required this.data,
    required this.photos,
    required this.onViewAll,
    required this.isFavorite,
    required this.updatingFavorite,
    required this.onFavorite,
    required this.onShare,
  });

  final _ViewData data;
  final List<_PhotoData> photos;
  final VoidCallback onViewAll;
  final bool isFavorite;
  final bool updatingFavorite;
  final VoidCallback onFavorite;
  final ValueChanged<Rect?> onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = photos.length.clamp(0, 5);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.xs,
            AppSpacing.screen,
            0,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final sideBySide = width >= 560 || count == 2;
              final heightLimit = (MediaQuery.sizeOf(context).height * .42)
                  .clamp(200.0, 340.0);
              final height = count == 0
                  ? 176.0
                  : (width * (sideBySide || count == 1 ? .66 : .84)).clamp(
                      200.0,
                      heightLimit,
                    );
              return SizedBox(
                height: height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      key: const ValueKey('restaurant-details-hero-image'),
                      borderRadius: BorderRadius.circular(20),
                      child: switch (count) {
                        0 => _PhotoPlaceholder(
                          branded: true,
                          label: l10n.noPhotosAvailable,
                        ),
                        1 => _lead(context),
                        _ when sideBySide => _sideBySide(context, count),
                        _ => Column(
                          children: [
                            Expanded(child: _lead(context)),
                            const SizedBox(height: AppSpacing.xxs),
                            SizedBox(
                              height: height * .27,
                              child: _row(context, 1, count),
                            ),
                          ],
                        ),
                      },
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
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PhotoControl(
          key: const ValueKey('restaurant-details-favorite'),
          label: isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
          onPressed: updatingFavorite ? null : onFavorite,
          isSelected: isFavorite,
          child: updatingFavorite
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
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(isFavorite),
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
              onShare(box.localToGlobal(Offset.zero) & box.size);
            },
            child: const Icon(Icons.ios_share_rounded),
          ),
        ),
      ],
    );
  }

  Widget _lead(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      _tile(context, 0),
      // Physical left in both directions: the watermark is on the right.
      Positioned(
        left: AppSpacing.xs,
        right: AppSpacing.xs,
        bottom: AppSpacing.xxs,
        child: Align(
          alignment: Alignment.bottomLeft,
          child: FilledButton.icon(
            key: const ValueKey('restaurant-details-view-all-photos'),
            onPressed: onViewAll,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primary,
              minimumSize: const Size(48, 36),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: Text(AppLocalizations.of(context).detailsViewAllPhotos),
          ),
        ),
      ),
    ],
  );

  Widget _sideBySide(BuildContext context, int count) {
    final firstRowEnd = count == 5 ? 3 : 2;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 3, child: _lead(context)),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(child: _row(context, 1, firstRowEnd)),
              if (count > 2) ...[
                const SizedBox(height: AppSpacing.xxs),
                Expanded(child: _row(context, firstRowEnd, count)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, int start, int end) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var index = start; index < end; index++) ...[
        if (index > start) const SizedBox(width: AppSpacing.xxs),
        Expanded(child: _tile(context, index)),
      ],
    ],
  );

  Widget _tile(BuildContext context, int index) {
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
          ? RestaurantCoverHero(restaurantId: data.id, child: image)
          : image,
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
  Widget build(BuildContext context) => Material(
    color: onDark ? const Color(0xFF322E2F) : AppColors.surface,
    type: MaterialType.circle,
    elevation: onDark ? 0 : 1,
    shadowColor: const Color(0x381C1B1B),
    child: Semantics(
      selected: isSelected,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        color: onDark ? Colors.white : AppColors.primary,
        iconSize: 21,
        icon: child,
      ),
    ),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.branded = false, this.label});

  final bool branded;
  final String? label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: branded ? const Color(0xFFF1ECE9) : AppColors.panel,
    child: Center(
      child: Semantics(
        label: label,
        image: true,
        child: branded
            ? Image.asset(
                AppAssets.thurayaLogo,
                width: 49,
                height: 57,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              )
            : const Icon(
                Icons.image_outlined,
                color: AppColors.textSecondary,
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
    this.loading = const ColoredBox(color: AppColors.panel),
  });

  final _PhotoData photo;
  final BoxFit fit;
  final bool decodeForLayout;
  final bool brandedFallback;
  final Widget loading;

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
        loading: loading,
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
        const Icon(Icons.photo_library_outlined, color: Colors.white, size: 16),
        const SizedBox(width: AppSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${current + 1} / $total',
            style: const TextStyle(color: Colors.white),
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
      backgroundColor: const Color(0xFF1C1B1B),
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
                  style: const TextStyle(color: Colors.white, fontSize: 15),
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
      loading: const Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      ),
    ),
  );
}
