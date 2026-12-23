import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/create_restaurant_review_sheet.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('AI screening is opt-in for each comment', (tester) async {
    bool? submitted;
    await tester.pumpWidget(
      _testApp((_, _, allowed) async {
        submitted = allowed;
      }),
    );
    await tester.tap(find.byKey(const ValueKey('review-star-4')));
    await tester.enterText(
      find.byKey(const ValueKey('review-comment-field')),
      'خدمة ممتازة',
    );
    await tester.pumpAndSettle();
    final consent = find.byType(CheckboxListTile);
    expect(tester.widget<CheckboxListTile>(consent).value, isFalse);
    await tester.ensureVisible(consent);
    await tester.tap(consent);
    await tester.pumpAndSettle();
    final submit = find.byKey(const ValueKey('review-submit-button'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(submitted, isTrue);
  });

  testWidgets('requires a whole-star rating and allows an empty comment', (
    tester,
  ) async {
    int? submittedStars;
    String? submittedComment;
    await tester.pumpWidget(
      _testApp((stars, comment, allowAi) async {
        expect(allowAi, isFalse);
        submittedStars = stars;
        submittedComment = comment;
      }),
    );

    final submit = find.byKey(const ValueKey('review-submit-button'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('review-star-4')));
    await tester.pump();
    expect(find.text('جيد جداً'), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);

    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(submittedStars, 4);
    expect(submittedComment, '');
  });

  testWidgets('keeps form state and shows a friendly duplicate error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp((_, _, _) async {
        throw const ApiException('raw server error', statusCode: 409);
      }),
    );

    await tester.tap(find.byKey(const ValueKey('review-star-5')));
    await tester.enterText(
      find.byKey(const ValueKey('review-comment-field')),
      'مطعم رائع',
    );
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('review-submit-button')),
    );
    await tester.tap(find.byKey(const ValueKey('review-submit-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('سبق أن قيّمت هذا الفرع. يمكنك تعديل تقييمك من حسابك.'),
      findsOneWidget,
    );
    expect(find.text('raw server error'), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('review-comment-field')))
          .controller
          ?.text,
      'مطعم رائع',
    );
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
  });
}

Widget _testApp(SubmitRestaurantReview onSubmit) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light,
    home: Scaffold(
      body: CreateRestaurantReviewSheet(
        restaurantName: 'مائدة الرياض',
        onSubmit: onSubmit,
      ),
    ),
  );
}
