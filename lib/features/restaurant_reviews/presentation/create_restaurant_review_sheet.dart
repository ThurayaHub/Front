import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

typedef SubmitRestaurantReview =
    Future<void> Function(int stars, String comment);

class CreateRestaurantReviewSheet extends StatefulWidget {
  const CreateRestaurantReviewSheet({
    super.key,
    required this.restaurantName,
    required this.onSubmit,
    this.initialStars,
    this.initialComment,
  });

  static const int commentMaxLength = 4000;

  final String restaurantName;
  final SubmitRestaurantReview onSubmit;
  final int? initialStars;
  final String? initialComment;

  @override
  State<CreateRestaurantReviewSheet> createState() =>
      _CreateRestaurantReviewSheetState();
}

class _CreateRestaurantReviewSheetState
    extends State<CreateRestaurantReviewSheet> {
  late final _commentController = TextEditingController(
    text: widget.initialComment,
  );
  late int _stars = widget.initialStars?.clamp(0, 5) ?? 0;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _canSubmit => !_isSubmitting && _stars > 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.onSubmit(_stars, _commentController.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = error.statusCode == 409
            ? AppLocalizations.of(context).reviewDuplicateError
            : AppLocalizations.of(context).reviewSubmitError;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = AppLocalizations.of(context).reviewSubmitError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.initialStars != null;
    final actionLabel = isEditing ? l10n.saveChanges : l10n.submitReview;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    return PopScope(
      canPop: !_isSubmitting,
      child: SafeArea(
        top: false,
        child: AnimatedPadding(
          duration: duration,
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.lg,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 34,
                        height: 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.panelBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  isEditing
                                      ? l10n.profileEditReview
                                      : l10n.writeYourReview,
                                  key: const ValueKey('review-sheet-title'),
                                  style: AppTextStyles.detailsTitle.copyWith(
                                    height: 1.12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                widget.restaurantName,
                                style: AppTextStyles.detailsMetadata,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonLabel,
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(false),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.yourRating,
                            style: AppTextStyles.reviewName,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 292),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                children: [
                                  for (var value = 1; value <= 5; value++)
                                    Expanded(
                                      child: Semantics(
                                        selected: value == _stars,
                                        label: l10n.detailsRatingValue(
                                          value.toString(),
                                        ),
                                        child: IconButton(
                                          key: ValueKey('review-star-$value'),
                                          tooltip: _ratingLabel(l10n, value),
                                          onPressed: _isSubmitting
                                              ? null
                                              : () => setState(() {
                                                  _stars = value;
                                                  _errorMessage = null;
                                                }),
                                          iconSize: 32,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minHeight: 48,
                                          ),
                                          icon: Icon(
                                            value <= _stars
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            color: value <= _stars
                                                ? const Color(0xFF88680D)
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (_stars > 0)
                            AnimatedSwitcher(
                              duration: duration,
                              child: Text(
                                _ratingLabel(l10n, _stars),
                                key: ValueKey('review-rating-label-$_stars'),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.reviewName.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.detailsOptionalComment,
                      style: AppTextStyles.reviewName,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      key: const ValueKey('review-comment-field'),
                      controller: _commentController,
                      enabled: !_isSubmitting,
                      maxLines: 5,
                      minLines: 3,
                      maxLength: CreateRestaurantReviewSheet.commentMaxLength,
                      textInputAction: TextInputAction.newline,
                      onChanged: (_) {
                        if (_errorMessage != null) {
                          setState(() => _errorMessage = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: l10n.reviewCommentHint,
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        alignLabelWithHint: true,
                        contentPadding: const EdgeInsets.all(AppSpacing.md),
                        border: _commentBorder(AppColors.panelBorder),
                        enabledBorder: _commentBorder(AppColors.textMuted),
                        focusedBorder: _commentBorder(
                          AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    if (_errorMessage case final message?) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          message,
                          key: const ValueKey('review-submit-error'),
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      key: const ValueKey('review-submit-button'),
                      onPressed: _canSubmit ? _submit : null,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: _isSubmitting
                          ? SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                semanticsLabel: actionLabel,
                                strokeWidth: 2.4,
                                color: AppColors.primary,
                              ),
                            )
                          : Text(actionLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _commentBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  String _ratingLabel(AppLocalizations l10n, int stars) {
    return switch (stars) {
      1 => l10n.reviewRatingBad,
      2 => l10n.reviewRatingAcceptable,
      3 => l10n.reviewRatingGood,
      4 => l10n.reviewRatingVeryGood,
      5 => l10n.reviewRatingExcellent,
      _ => '',
    };
  }
}
