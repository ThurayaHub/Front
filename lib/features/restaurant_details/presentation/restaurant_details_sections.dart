part of 'restaurant_details_redesigned_page.dart';

class _SectionScroll extends StatelessWidget {
  const _SectionScroll({
    super.key,
    required this.storageKey,
    required this.gutter,
    required this.slivers,
  });

  final String storageKey;
  final double gutter;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: PageStorageKey(storageKey),
    slivers: [
      SliverOverlapInjector(
        handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.lg,
          gutter,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        sliver: SliverMainAxisGroup(slivers: slivers),
      ),
    ],
  );
}

class _Description extends StatefulWidget {
  const _Description(this.text);

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      key: const ValueKey('restaurant-details-about'),
      builder: (context, constraints) {
        final style = DefaultTextStyle.of(
          context,
        ).style.merge(context.styles.detailsBody);
        final direction = _contentDirection(context, widget.text);
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: direction,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 5,
        )..layout(maxWidth: constraints.maxWidth);
        final canExpand = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: ThurayaMotion.duration(
                context,
                ThurayaMotion.selection,
              ),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.topStart,
              child: Text(
                widget.text,
                style: style,
                textDirection: direction,
                textAlign: _pageTextAlignment(context),
                maxLines: canExpand && !_expanded ? 5 : null,
                overflow: canExpand && !_expanded
                    ? TextOverflow.ellipsis
                    : null,
              ),
            ),
            if (canExpand)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  // No start padding, so the label lines up with the text.
                  style: ThurayaButtonStyles.tertiary(context).copyWith(
                    padding: const WidgetStatePropertyAll(
                      EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    ),
                  ),
                  child: Text(_expanded ? l10n.showLess : l10n.readMore),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ThurayaSection extends StatelessWidget {
  const _ThurayaSection({
    required this.data,
    required this.gutter,
    this.details,
  });
  final RestaurantDetailsDto? details;

  final _ViewData data;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = data.content;
    final dishes = content?.dishes ?? const <RestaurantDishDto>[];
    final ratings = content?.ratings;
    return _SectionScroll(
      storageKey: 'restaurant-thuraya-scroll',
      gutter: gutter,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (details?.visitedBranch case final visit?) ...[
                // Information, not a link: quiet text with a place icon.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 20,
                      color: context.colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        visit.id == details?.branch?.id
                            ? l10n.visitedThisBranch
                            : l10n.visitedOtherBranch(
                                visit.label(l10n.localeName),
                              ),
                        key: const ValueKey('visit-notice'),
                        style: context.styles.supporting.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (data.description.isNotEmpty) ...[
                _SectionTitle(l10n.overviewTab),
                const SizedBox(height: AppSpacing.sm),
                _Description(data.description),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (data.hasStar) ...[
                _ThurayaAward(),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (dishes.isNotEmpty) ...[
                _SectionTitle(l10n.detailsWhatWeTried),
                const SizedBox(height: AppSpacing.sm),
                for (final (index, dish) in dishes.indexed) ...[
                  if (index > 0)
                    Divider(
                      height: AppSpacing.xl,
                      color: context.colors.panelBorder,
                    ),
                  _EditorialDish(dish: dish),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
              if (ratings != null) ...[
                _SectionTitle(l10n.detailsThurayaRating),
                const SizedBox(height: AppSpacing.sm),
                _EditorialCategories(ratings),
              ] else if (!data.hasStar && dishes.isEmpty)
                const _NotReviewedYet(),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotReviewedYet extends StatelessWidget {
  const _NotReviewedYet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const ValueKey('restaurant-details-not-reviewed'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        children: [
          const ThurayaLogo(height: 52, semanticLabel: null),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.detailsNoThurayaEvaluation,
            textAlign: TextAlign.center,
            style: context.styles.titleCompact,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.detailsNoThurayaHint,
            textAlign: TextAlign.center,
            style: context.styles.supporting.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialDish extends StatelessWidget {
  const _EditorialDish({required this.dish});

  final RestaurantDishDto dish;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final name = _localizedContent(language, dish.name, dish.nameArabic) ?? '';
    final comment = _localizedContent(
      language,
      dish.comment,
      dish.commentArabic,
    );
    final photos = _distinctPhotos(dish.photos.map(_PhotoData.fromMedia));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (photos.isNotEmpty) ...[
          // 16:10, like the header and the Photos tab.
          AspectRatio(
            aspectRatio: 1.6,
            child: _PhotoTile(photos: photos, index: 0, radius: AppRadius.lg),
          ),
          if (photos.length > 1) ...[
            const SizedBox(height: AppSpacing.xs),
            _PhotoStrip(photos: photos, start: 1),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          name,
          style: context.styles.titleCompact,
          textDirection: _contentDirection(context, name),
          textAlign: _pageTextAlignment(context),
        ),
        if (comment != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            comment,
            style: context.styles.detailsBody,
            textDirection: _contentDirection(context, comment),
            textAlign: _pageTextAlignment(context),
          ),
        ],
      ],
    );
  }
}

class _EditorialCategories extends StatelessWidget {
  const _EditorialCategories(this.ratings);

  final ThurayaCategoryRatingsDto ratings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final categories = [
      (l10n.detailsTaste, ratings.taste),
      (l10n.detailsQualityForPrice, ratings.foodQualityForPrice),
      (l10n.detailsAtmosphere, ratings.atmosphere),
      (l10n.detailsService, ratings.service),
    ];
    // One grouped panel; "out of 5" is said once at the top and read out
    // on every row.
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: colors.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            key: const ValueKey('restaurant-details-thuraya-average'),
            label: l10n.detailsThurayaAverage,
            value: l10n.detailsRatingValue(_rating(ratings.average)),
            child: ExcludeSemantics(
              child: Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _rating(ratings.average),
                    textDirection: TextDirection.ltr,
                    style: context.styles.titleScreen.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.outOfFive, style: context.styles.titleCompact),
                      Text(
                        l10n.detailsThurayaAverage,
                        style: context.styles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Divider(height: AppSpacing.lg, color: colors.panelBorder),
          for (final (index, (label, value)) in categories.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            Semantics(
              label: label,
              value: l10n.detailsRatingValue(_rating(value)),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(label, style: context.styles.body),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          _rating(value),
                          textDirection: TextDirection.ltr,
                          style: context.styles.titleCompact.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    LinearProgressIndicator(
                      value: (value / 5).clamp(0, 1),
                      minHeight: 6,
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                      color: colors.primary,
                      backgroundColor: colors.panel,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.content,
    required this.gutter,
    required this.onOpenMenu,
  });

  final RestaurantEditorialDto? content;
  final double gutter;
  final ValueChanged<Uri> onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = RestaurantExternalActions.safeWebUri(content?.menuUrl);
    final photos = _distinctPhotos(
      (content?.menuPhotos ?? const <RestaurantMediaDto>[]).map(
        _PhotoData.fromMedia,
      ),
    );
    return _SectionScroll(
      storageKey: 'restaurant-menu-scroll',
      gutter: gutter,
      slivers: [
        if (url != null)
          SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const ValueKey('restaurant-menu-link'),
                style: ThurayaButtonStyles.secondary(context),
                onPressed: () => onOpenMenu(url),
                icon: const Icon(Icons.open_in_new_rounded, size: 20),
                label: Text(l10n.detailsOpenMenu),
              ),
            ),
          ),
        if (photos.isNotEmpty) ...[
          if (url != null)
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (photos.length == 1)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: .88,
                    child: _PhotoTile(
                      key: const ValueKey('restaurant-menu-image-0'),
                      photos: photos,
                      index: 0,
                      fit: BoxFit.contain,
                      // A menu page keeps its shape; no frame around it.
                      background: Colors.transparent,
                    ),
                  ),
                ),
              ),
            )
          else
            _PhotoGrid(photos: photos, menu: true),
        ],
        if (url == null && photos.isEmpty)
          SliverToBoxAdapter(
            child: _SectionMessage(
              key: const ValueKey('restaurant-menu-empty'),
              icon: Icons.restaurant_menu_outlined,
              title: l10n.detailsNoMenu,
            ),
          ),
      ],
    );
  }
}

class _AwardMark extends StatelessWidget {
  const _AwardMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ThurayaStarBadge(
      hasThurayaStar: true,
      size: size,
      variant: ThurayaStarBadgeVariant.iconOnly,
    ),
  );
}

class _ThurayaAward extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('restaurant-details-editorial-award'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.awardFill,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: context.colors.awardBorder),
      ),
      child: Row(
        children: [
          const _AwardMark(size: 40),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.thurayaStar,
                    style: context.styles.titleCompact,
                  ),
                ),
                Text(
                  l10n.detailsAwardExplanation,
                  style: context.styles.supporting.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Reviews extends StatelessWidget {
  final int? branchId;
  const _Reviews({
    this.branchId,
    required this.data,
    required this.gutter,
    required this.reviews,
    required this.status,
    required this.onRetry,
    required this.onWriteReview,
  });

  final _ViewData data;
  final double gutter;
  final List<RestaurantReview> reviews;
  final _ReviewStatus status;
  final Future<void> Function() onRetry;
  final VoidCallback onWriteReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionScroll(
      key: const ValueKey('restaurant-reviews-list'),
      storageKey: branchId == null
          ? 'restaurant-reviews-scroll'
          : 'restaurant-reviews-scroll-$branchId',
      gutter: gutter,
      slivers: [
        SliverToBoxAdapter(
          child: _ReviewSummary(
            rating: data.userRating,
            count: data.reviewCount,
            distribution: status == _ReviewStatus.ready
                ? _ratingDistribution(reviews, data.reviewCount)
                : null,
            onWriteReview: onWriteReview,
          ),
        ),
        if (reviews.isNotEmpty)
          SliverList.separated(
            itemCount: reviews.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: context.colors.panelBorder),
            itemBuilder: (_, index) => _ReviewCard(reviews[index]),
          ),
        if ((status == _ReviewStatus.loading || status == _ReviewStatus.idle) &&
            reviews.isEmpty)
          SliverToBoxAdapter(
            child: Semantics(
              key: const ValueKey('restaurant-reviews-loading'),
              liveRegion: true,
              label: l10n.loadingReviews,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Column(
                  children: [
                    _SkeletonBlock(height: 54),
                    SizedBox(height: AppSpacing.sm),
                    _SkeletonBlock(height: 54),
                  ],
                ),
              ),
            ),
          ),
        if (status == _ReviewStatus.error)
          SliverToBoxAdapter(
            child: _SectionMessage(
              key: const ValueKey('restaurant-reviews-error'),
              icon: Icons.cloud_off_outlined,
              title: l10n.reviewsLoadError,
              action: TextButton(onPressed: onRetry, child: Text(l10n.retry)),
            ),
          ),
        if (status == _ReviewStatus.ready && reviews.isEmpty)
          SliverToBoxAdapter(
            child: _SectionMessage(
              key: const ValueKey('restaurant-reviews-empty'),
              icon: Icons.reviews_outlined,
              title: l10n.noReviewsYet,
            ),
          ),
      ],
    );
  }
}

List<int>? _ratingDistribution(List<RestaurantReview> reviews, int total) {
  if (total <= 0 || reviews.length != total) return null;
  final counts = List.filled(5, 0);
  for (final review in reviews) {
    if (review.stars < 1 || review.stars > 5) return null;
    counts[review.stars - 1]++;
  }
  return counts;
}

class _ReviewSummary extends StatelessWidget {
  const _ReviewSummary({
    required this.rating,
    required this.count,
    required this.distribution,
    required this.onWriteReview,
  });

  final double? rating;
  final int count;
  final List<int>? distribution;
  final VoidCallback onWriteReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (rating case final value?)
          Semantics(
            label: l10n.detailsRatingValue(_rating(value)),
            child: ExcludeSemantics(
              child: Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _rating(value),
                    textDirection: TextDirection.ltr,
                    style: context.styles.detailsTitle.copyWith(
                      fontSize: 38,
                      height: 1.1,
                    ),
                  ),
                  RatingStars(
                    rating: value,
                    starSize: 20,
                    fillColor: context.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        if (count > 0)
          Text(
            l10n.detailsReviewCount(count),
            style: context.styles.detailsMetadata,
          ),
      ],
    );
    final counts = distribution;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rating != null || count > 0) ...[
            _SectionTitle(l10n.communityRating),
            const SizedBox(height: AppSpacing.xs),
            if (counts == null)
              summary
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final chart = _RatingBreakdown(counts: counts, total: count);
                  final stacked =
                      constraints.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(14) > 19;
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        summary,
                        const SizedBox(height: AppSpacing.md),
                        chart,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 3, child: summary),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(flex: 4, child: chart),
                    ],
                  );
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: onWriteReview,
              icon: const Icon(Icons.rate_review_outlined, size: 20),
              label: Text(l10n.writeYourReview),
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBreakdown extends StatelessWidget {
  const _RatingBreakdown({required this.counts, required this.total});

  final List<int> counts;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = MaterialLocalizations.of(context);
    return Semantics(
      key: const ValueKey('restaurant-rating-breakdown'),
      container: true,
      label: l10n.detailsRatingBreakdown,
      child: Column(
        children: [
          for (var rating = 5; rating > 0; rating--)
            Semantics(
              label: l10n.detailsRatingBreakdownValue(
                rating,
                counts[rating - 1],
              ),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Text(
                      numbers.formatDecimal(rating),
                      style: context.styles.detailsCaption,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: counts[rating - 1] / total,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: context.colors.panelBorder,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(27),
                      child: Text(
                        numbers.formatDecimal(counts[rating - 1]),
                        key: ValueKey('restaurant-rating-count-$rating'),
                        textAlign: TextAlign.end,
                        style: context.styles.detailsCaption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review);

  final RestaurantReview review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = review.reviewerName.trim();
    final comment = review.comment?.trim();
    final avatar = RestaurantExternalActions.safeWebUri(review.profilePhotoUrl);
    final photos = _distinctPhotos(review.photos.map(_PhotoData.fromGuest));
    final initials = CircleAvatar(
      radius: 20,
      backgroundColor: context.colors.selection,
      foregroundColor: context.colors.primary,
      child: name.isEmpty
          ? const Icon(Icons.person_outline_rounded)
          : Text(name.characters.first, style: context.styles.reviewName),
    );
    return Padding(
      key: ValueKey('review-card-${review.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: avatar == null
                    ? initials
                    : SizedBox.square(
                        dimension: 40,
                        child: ClipOval(
                          child: RestaurantImage(
                            source: avatar.toString(),
                            cacheWidth: 128,
                            fallback: initials,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(name, style: context.styles.reviewName),
                    Text(
                      MaterialLocalizations.of(
                        context,
                      ).formatShortDate(review.createdAtUtc.toLocal()),
                      style: context.styles.detailsCaption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                label: l10n.detailsRatingValue(_rating(review.ratingOutOfFive)),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 19,
                        color: context.colors.textSecondary,
                      ),
                      Text(
                        _rating(review.ratingOutOfFive),
                        style: context.styles.rating,
                      ),
                    ],
                  ),
                ),
              ),
              ModerationMenu(reviewId: review.id),
            ],
          ),
          if (comment?.isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              comment!,
              key: ValueKey('review-comment-${review.id}'),
              style: context.styles.detailsBody.copyWith(height: 1.5),
              textDirection: _contentDirection(context, comment),
              textAlign: _pageTextAlignment(context),
            ),
          ],
          if (photos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _PhotoStrip(photos: photos),
          ],
        ],
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  final int? branchId;
  const _Photos({this.branchId, required this.photos, required this.gutter});

  final List<_PhotoData> photos;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final restaurant = [
      for (final photo in photos)
        if (!photo.isGuest) photo,
    ];
    final guests = [
      for (final photo in photos)
        if (photo.isGuest) photo,
    ];
    // The viewer follows the order on screen: restaurant photos, then guests.
    final ordered = [...restaurant, ...guests];
    return _SectionScroll(
      storageKey: branchId == null
          ? 'restaurant-photos-scroll'
          : 'restaurant-photos-scroll-$branchId',
      gutter: gutter,
      slivers: [
        if (ordered.isEmpty)
          SliverToBoxAdapter(
            child: _SectionMessage(
              key: const ValueKey('restaurant-photos-empty'),
              icon: Icons.photo_library_outlined,
              title: l10n.noPhotosAvailable,
            ),
          )
        else ...[
          if (restaurant.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _PhotoGroupTitle(
                key: const ValueKey('restaurant-photos-restaurant'),
                title: l10n.detailsRestaurantPhotos,
                count: restaurant.length,
              ),
            ),
            SliverToBoxAdapter(
              child: AspectRatio(
                aspectRatio: 1.6,
                child: _PhotoTile(
                  key: _galleryKey(0),
                  photos: ordered,
                  index: 0,
                  radius: AppRadius.lg,
                ),
              ),
            ),
            if (restaurant.length > 1) ...[
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs)),
              _PhotoGrid(photos: ordered, start: 1, end: restaurant.length),
            ],
          ],
          if (guests.isNotEmpty) ...[
            if (restaurant.isNotEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            SliverToBoxAdapter(
              child: _PhotoGroupTitle(
                key: const ValueKey('restaurant-photos-guests'),
                title: l10n.detailsGuestPhotos,
                count: guests.length,
              ),
            ),
            _PhotoGrid(
              photos: ordered,
              start: restaurant.length,
              end: ordered.length,
            ),
          ],
        ],
      ],
    );
  }
}

/// A group heading in the Photos tab, with the number of photos in it.
class _PhotoGroupTitle extends StatelessWidget {
  const _PhotoGroupTitle({super.key, required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: title, style: context.styles.titleCompact),
            const TextSpan(text: '  '),
            TextSpan(
              text: '$count',
              style: context.styles.supporting.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

ValueKey<String> _galleryKey(int index) => index == 0
    ? const ValueKey('restaurant-photo-cover')
    : ValueKey('restaurant-gallery-image-${index - 1}');

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({
    required this.photos,
    this.menu = false,
    this.start = 0,
    this.end,
  });

  /// Every photo the viewer can page through.
  final List<_PhotoData> photos;
  final bool menu;

  /// The slice of [photos] this grid shows.
  final int start;
  final int? end;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 240,
      mainAxisSpacing: AppSpacing.xs,
      crossAxisSpacing: AppSpacing.xs,
      childAspectRatio: menu ? .78 : 1.13,
    ),
    itemCount: (end ?? photos.length) - start,
    itemBuilder: (context, offset) {
      final index = start + offset;
      return _PhotoTile(
        key: menu
            ? ValueKey('restaurant-menu-image-$index')
            : _galleryKey(index),
        photos: photos,
        index: index,
        fit: menu ? BoxFit.contain : BoxFit.cover,
        radius: menu ? 14 : AppRadius.md,
      );
    },
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photos,
    required this.index,
    this.fit = BoxFit.cover,
    this.radius = 14,
    this.background,
  });

  final List<_PhotoData> photos;
  final int index;
  final BoxFit fit;
  final double radius;

  /// Behind the photo while it loads, or around a contained one.
  final Color? background;

  @override
  Widget build(BuildContext context) => Material(
    color: background ?? context.colors.panel,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(radius),
    child: _OpenPhoto(
      photo: photos[index],
      index: index,
      total: photos.length,
      onTap: () => _openViewer(context, photos, index),
      child: _DetailPhoto(
        photo: photos[index],
        fit: fit,
        decodeForLayout: true,
      ),
    ),
  );
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.photos, this.start = 0});

  final List<_PhotoData> photos;
  final int start;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (var index = start; index < photos.length; index++)
        SizedBox.square(
          dimension: 68,
          child: _PhotoTile(photos: photos, index: index),
        ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: context.styles.titleCard),
  );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    this.radius = 10,
    this.width = double.infinity,
  });

  final double height;
  final double radius;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _SectionMessage extends StatelessWidget {
  const _SectionMessage({
    super.key,
    required this.icon,
    required this.title,
    this.action,
  });

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 30, color: context.colors.primary),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.styles.detailsMetadata,
        ),
        if (action case final button?) ...[
          const SizedBox(height: AppSpacing.xxs),
          button,
        ],
      ],
    ),
  );
}
