part of 'restaurant_details_redesigned_page.dart';

class _HeroGallery extends StatefulWidget {
  const _HeroGallery({
    required this.data,
    required this.isFavorite,
    required this.updatingFavorite,
    required this.onFavorite,
    required this.onShare,
  });

  final _ViewData data;
  final bool isFavorite;
  final bool updatingFavorite;
  final VoidCallback onFavorite;
  final ValueChanged<Rect?> onShare;

  @override
  State<_HeroGallery> createState() => _HeroGalleryState();
}

class _HeroGalleryState extends State<_HeroGallery> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = widget.data.photos;
    final viewport = MediaQuery.sizeOf(context);
    final height = (viewport.width * .72).clamp(
      184.0,
      (viewport.height * .43).clamp(198.0, 414.0),
    );
    return SizedBox(
      height: photos.isEmpty ? 166 : height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photos.isEmpty)
            _PhotoPlaceholder(
              key: const ValueKey('restaurant-details-hero-image'),
              branded: true,
              label: l10n.noPhotosAvailable,
            )
          else
            PageView.builder(
              key: const ValueKey('restaurant-details-hero-image'),
              itemCount: photos.length,
              onPageChanged: (index) => setState(() => _current = index),
              itemBuilder: (context, index) {
                final photo = photos[index];
                final image = _DetailPhoto(
                  photo: photo,
                  decodeForLayout: true,
                  brandedFallback: true,
                );
                return _OpenPhoto(
                  photo: photo,
                  index: index,
                  total: photos.length,
                  onTap: () => _openViewer(context, photos, index),
                  child: index == 0
                      ? RestaurantCoverHero(
                          restaurantId: widget.data.id,
                          child: image,
                        )
                      : image,
                );
              },
            ),
          PositionedDirectional(
            start: AppSpacing.md,
            end: AppSpacing.md,
            top: AppSpacing.sm,
            child: Row(
              children: [
                _PhotoControl(
                  key: const ValueKey('restaurant-details-back'),
                  label: l10n.back,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const BackButtonIcon(),
                ),
                const Spacer(),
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
            ),
          ),
          if (photos.isNotEmpty)
            PositionedDirectional(
              end: AppSpacing.md,
              bottom: AppSpacing.sm,
              child: _PhotoCount(
                current: _current.clamp(0, photos.length - 1),
                total: photos.length,
                onPressed: () => _openViewer(
                  context,
                  photos,
                  _current.clamp(0, photos.length - 1),
                ),
              ),
            ),
        ],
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
  const _PhotoPlaceholder({super.key, this.branded = false, this.label});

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
  });

  final _PhotoData photo;
  final BoxFit fit;
  final bool decodeForLayout;
  final bool brandedFallback;

  @override
  Widget build(BuildContext context) {
    final fallback = _PhotoPlaceholder(branded: brandedFallback);
    if (photo.url.startsWith('assets/')) {
      return Image.asset(
        photo.url,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => RestaurantImage(
        source: photo.url,
        fallback: fallback,
        fit: fit,
        // On Web, an uploads host may serve public images without CORS headers.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        cacheWidth: decodeForLayout && constraints.hasBoundedWidth
            ? (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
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
  const _PhotoCount({
    required this.current,
    required this.total,
    this.onPressed,
  });

  final int current;
  final int total;
  final VoidCallback? onPressed;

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
      liveRegion: onPressed == null,
      button: onPressed != null,
      child: Material(
        color: const Color(0xE5211D1E),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: ExcludeSemantics(child: content),
            ),
          ),
        ),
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    final rtl = Directionality.of(context) == TextDirection.rtl;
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
                onPageChanged: (index) => setState(() => _current = index),
                itemBuilder: (context, index) => _ZoomablePhoto(
                  photo: widget.photos[index],
                  active: _current == index,
                  onSwipe: (direction) {
                    if (_current == index) {
                      _goTo(index + (rtl ? direction : -direction));
                    }
                  },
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
    required this.onSwipe,
  });

  final _PhotoData photo;
  final bool active;
  final ValueChanged<int> onSwipe;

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
    if (zoomed || details.pointerCount != 1) _canSwipe = false;
    if (_canSwipe) _drag += details.focalPointDelta;
  }

  void _endInteraction(ScaleEndDetails _) {
    if (_canSwipe &&
        _drag.dx.abs() >= 48 &&
        _drag.dx.abs() > _drag.dy.abs() * 1.4) {
      widget.onSwipe(_drag.dx.sign.toInt());
    }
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
    child: _DetailPhoto(photo: widget.photo, fit: BoxFit.contain),
  );
}
