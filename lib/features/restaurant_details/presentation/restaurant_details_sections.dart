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
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                ),
                child: Text(_expanded ? l10n.showLess : l10n.readMore),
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
    final editorial = data.editorial;
    final latest = editorial?.latestReview;
    // The category average replaces the older scores. Their written reviews
    // stay, together under one heading.
    final showOldScores = ratings == null;
    bool isShown(String? comment) =>
        showOldScores || comment?.trim().isNotEmpty == true;
    final essays = [
      ?latest,
      for (final entry in editorial?.history ?? const <ThurayaReviewDto>[])
        if (entry.id != latest?.id) entry,
    ].where((entry) => isShown(entry.comment)).toList();
    final evaluations = data.thurayaEvaluations
        .where((entry) => isShown(entry.comment))
        .toList();
    final editorialRating = showOldScores
        ? editorial?.averageRating ?? latest?.rating
        : null;
    final evaluationRating = showOldScores ? data.thurayaRating : null;
    final hasAdminRatings = evaluationRating != null || evaluations.isNotEmpty;
    return _SectionScroll(
      storageKey: 'restaurant-thuraya-scroll',
      gutter: gutter,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (details?.visitedBranch case final visit?) ...[
                Text(
                  visit.id == details?.branch?.id
                      ? l10n.visitedThisBranch
                      : l10n.visitedOtherBranch(visit.label(l10n.localeName)),
                  key: const ValueKey('visit-notice'),
                  style: context.styles.detailsBody.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (data.description.isNotEmpty) ...[
                _SectionTitle(l10n.overviewTab),
                const SizedBox(height: AppSpacing.xs),
                _Description(data.description),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (data.hasStar) ...[
                _ThurayaAward(),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (dishes.isNotEmpty) ...[
                _SectionTitle(l10n.detailsWhatWeTried),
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
                const SizedBox(height: AppSpacing.xl),
              ],
              if (editorialRating != null || essays.isNotEmpty) ...[
                _EditorialHeading(
                  title: l10n.detailsPastThurayaReviews,
                  rating: editorialRating,
                  scale: l10n.outOfTen,
                ),
                for (final (index, essay) in essays.indexed)
                  _EditorialEntry(
                    key: ValueKey('restaurant-details-editorial-${essay.id}'),
                    date: essay.createdAtUtc,
                    updated: essay.updatedAtUtc,
                    rating: essay.rating,
                    scale: l10n.outOfTen,
                    showRating:
                        showOldScores &&
                        (essays.length > 1 || essay.rating != editorialRating),
                    comment: essay.comment,
                    separated: index != 0,
                  ),
                if (showOldScores && hasAdminRatings)
                  const SizedBox(height: AppSpacing.xl),
              ],
              if (hasAdminRatings) ...[
                if (showOldScores || essays.isEmpty)
                  _EditorialHeading(
                    title: showOldScores
                        ? l10n.thurayaEvaluations
                        : l10n.detailsPastThurayaReviews,
                    rating: evaluationRating,
                    scale: l10n.outOfFive,
                    scoreKey: const ValueKey(
                      'restaurant-details-thuraya-rating',
                    ),
                  ),
                for (final (index, entry) in evaluations.indexed)
                  _EditorialEntry(
                    key: ValueKey(
                      'restaurant-details-admin-rating-${entry.id}',
                    ),
                    dateKey: ValueKey(
                      'restaurant-details-admin-rating-date-${entry.id}',
                    ),
                    date: entry.createdAtUtc,
                    updated: entry.updatedAtUtc,
                    rating: entry.stars,
                    scale: l10n.outOfFive,
                    showRating: showOldScores,
                    comment: entry.comment,
                    separated:
                        index != 0 || (!showOldScores && essays.isNotEmpty),
                  ),
              ],
              if (editorialRating == null &&
                  essays.isEmpty &&
                  !hasAdminRatings &&
                  !data.hasStar &&
                  dishes.isEmpty &&
                  ratings == null)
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
            style: context.styles.reviewName,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.detailsNoThurayaHint,
            textAlign: TextAlign.center,
            style: context.styles.detailsMetadata.copyWith(
              fontSize: 14,
              height: 20 / 14,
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
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos.isNotEmpty) ...[
            AspectRatio(
              aspectRatio: 1.75,
              child: _PhotoTile(photos: photos, index: 0),
            ),
            if (photos.length > 1) ...[
              const SizedBox(height: AppSpacing.xs),
              _PhotoStrip(photos: photos, start: 1),
            ],
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            name,
            style: context.styles.cardTitle.copyWith(fontSize: 18),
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
      ),
    );
  }
}

class _EditorialCategories extends StatelessWidget {
  const _EditorialCategories(this.ratings);

  final ThurayaCategoryRatingsDto ratings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = [
      (l10n.detailsTaste, ratings.taste),
      (l10n.detailsQualityForPrice, ratings.foodQualityForPrice),
      (l10n.detailsAtmosphere, ratings.atmosphere),
      (l10n.detailsService, ratings.service),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          key: const ValueKey('restaurant-details-thuraya-average'),
          label: l10n.detailsThurayaAverage,
          value: l10n.detailsRatingValue(_rating(ratings.average)),
          child: ExcludeSemantics(
            child: Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _rating(ratings.average),
                  textDirection: TextDirection.ltr,
                  style: context.styles.detailsTitle.copyWith(
                    color: context.colors.primary,
                    fontSize: 38,
                    height: 1.1,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.outOfFive, style: context.styles.reviewName),
                    Text(
                      l10n.detailsThurayaAverage,
                      style: context.styles.detailsCaption,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (index, (label, value)) in categories.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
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
                        child: Text(
                          label,
                          style: context.styles.detailsMetadata.copyWith(
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text.rich(
                        TextSpan(
                          text: _rating(value),
                          style: context.styles.cardTitle.copyWith(
                            color: context.colors.primary,
                            fontSize: 18,
                          ),
                          children: [
                            TextSpan(
                              text: ' / 5',
                              style: context.styles.detailsCaption,
                            ),
                          ],
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  LinearProgressIndicator(
                    value: (value / 5).clamp(0, 1),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                    color: context.colors.primary,
                    backgroundColor: context.colors.selection,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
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
              child: OutlinedButton.icon(
                key: const ValueKey('restaurant-menu-link'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  side: BorderSide(color: context.colors.textMuted),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => onOpenMenu(url),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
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
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.awardFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.awardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AwardMark(size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(l10n.thurayaStar),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.detailsAwardExplanation,
                  style: context.styles.detailsMetadata.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialHeading extends StatelessWidget {
  const _EditorialHeading({
    required this.title,
    required this.rating,
    required this.scale,
    this.scoreKey,
  });

  final String title;
  final double? rating;
  final String scale;
  final Key? scoreKey;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.xxs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _SectionTitle(title),
      if (rating case final value?)
        _EditorialScore(
          key: scoreKey,
          rating: value,
          scale: scale,
          featured: true,
        ),
    ],
  );
}

class _EditorialScore extends StatelessWidget {
  const _EditorialScore({
    super.key,
    required this.rating,
    required this.scale,
    this.featured = false,
  });

  final double rating;
  final String scale;
  final bool featured;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xxs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        _rating(rating),
        textDirection: TextDirection.ltr,
        style: context.styles.detailsRating.copyWith(
          color: context.colors.primary,
          fontSize: featured ? 24 : 16,
        ),
      ),
      Text(scale, style: context.styles.detailsCaption),
    ],
  );
}

class _EditorialEntry extends StatelessWidget {
  const _EditorialEntry({
    super.key,
    required this.date,
    this.dateKey,
    this.updated,
    required this.rating,
    required this.scale,
    this.showRating = true,
    this.comment,
    required this.separated,
  });

  final DateTime date;
  final Key? dateKey;
  final DateTime? updated;
  final double rating;
  final String scale;
  final bool showRating;
  final String? comment;
  final bool separated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localizations = MaterialLocalizations.of(context);
    final note = comment?.trim();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (separated) ...[
            Divider(height: 1, color: context.colors.panelBorder),
            const SizedBox(height: AppSpacing.md),
          ],
          if (note?.isNotEmpty == true) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: context.colors.quoteBorder,
                    width: 2,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
                child: Text(
                  note!,
                  style: context.styles.detailsBody.copyWith(
                    color: context.colors.textPrimary,
                  ),
                  textDirection: _contentDirection(context, note),
                  textAlign: _pageTextAlignment(context),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showRating) _EditorialScore(rating: rating, scale: scale),
              Text(
                l10n.thurayaRatedOn(
                  localizations.formatShortDate(date.toLocal()),
                ),
                key: dateKey,
                style: context.styles.detailsCaption,
              ),
              if (updated case final value?)
                Text(
                  l10n.thurayaRatingUpdatedOn(
                    localizations.formatShortDate(value.toLocal()),
                  ),
                  style: context.styles.detailsCaption,
                ),
            ],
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
    final photos = _distinctPhotos(review.photos.map(_PhotoData.fromMedia));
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
    return _SectionScroll(
      storageKey: branchId == null
          ? 'restaurant-photos-scroll'
          : 'restaurant-photos-scroll-$branchId',
      gutter: gutter,
      slivers: [
        if (photos.isEmpty)
          SliverToBoxAdapter(
            child: _SectionMessage(
              key: const ValueKey('restaurant-photos-empty'),
              icon: Icons.photo_library_outlined,
              title: l10n.noPhotosAvailable,
            ),
          )
        else
          _PhotoGrid(photos: photos),
      ],
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos, this.menu = false});

  final List<_PhotoData> photos;
  final bool menu;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 240,
      mainAxisSpacing: AppSpacing.xs,
      crossAxisSpacing: AppSpacing.xs,
      childAspectRatio: menu ? .78 : 1.13,
    ),
    itemCount: photos.length,
    itemBuilder: (context, index) => _PhotoTile(
      key: menu
          ? ValueKey('restaurant-menu-image-$index')
          : index == 0
          ? const ValueKey('restaurant-photo-cover')
          : ValueKey('restaurant-gallery-image-${index - 1}'),
      photos: photos,
      index: index,
      fit: menu ? BoxFit.contain : BoxFit.cover,
    ),
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photos,
    required this.index,
    this.fit = BoxFit.cover,
  });

  final List<_PhotoData> photos;
  final int index;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.panel,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(14),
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
    child: Text(title, style: context.styles.cardTitle),
  );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height, this.radius = 10});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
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
