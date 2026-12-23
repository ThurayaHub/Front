import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/auth_service.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/auth/auth_session_store.dart';
import 'package:thuraya/core/auth/models/auth_models.dart';
import 'package:thuraya/core/localization/app_locale_controller.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/account_page.dart';
import 'package:thuraya/features/account/presentation/profile_controllers.dart';
import 'package:thuraya/features/account/presentation/profile_details_page.dart';
import 'package:thuraya/features/account/presentation/profile_favorites_page.dart';
import 'package:thuraya/features/account/presentation/profile_reviews_page.dart';
import 'package:thuraya/features/account/services/profile_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  for (final (language, mode, width) in [
    ('ar', ThemeMode.dark, 320.0),
    ('en', ThemeMode.light, 720.0),
  ]) {
    testWidgets('delete account requires an explicit final tap in $language', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final gateway = _ProfileGateway()..phone = '+966500000000';
      final auth = await _authenticatedController();
      final controller = ProfileDetailsController(gateway: gateway);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        AuthScope(
          controller: auth,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(width < 400 ? 1.4 : 1)),
              child: child!,
            ),
            initialRoute: '/details',
            home: const Scaffold(key: ValueKey('guest-home')),
            routes: {
              '/details': (_) => ProfileDetailsPage(controller: controller),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final strings = AppLocalizations.of(
        tester.element(find.byType(ProfileDetailsPage)),
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      expect(find.text(strings.deleteAccount), findsNothing);
      await tester.scrollUntilVisible(
        find.text(strings.manageAccount),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(find.text(strings.manageAccount));
      expect(find.text(strings.deletionWarning), findsOneWidget);
      await tap(find.text(strings.cancel));
      expect(gateway.deletionRequests, 0);
      await tap(find.text(strings.manageAccount));
      await tap(find.text(strings.sendDeletionCode));
      expect(gateway.deletionRequests, 1);
      final field = find.byKey(const ValueKey('profile-phone-code'));
      await tester.enterText(field, '0000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(gateway.deletionCodes, isEmpty);
      await tap(find.text(strings.deletePermanently));
      expect(find.text(strings.profilePhoneCodeInvalid), findsOneWidget);
      expect(auth.isAuthenticated, isTrue);
      await tap(find.text(strings.resendCode));
      expect(gateway.deletionRequests, 2);
      await tester.enterText(field, '123456');
      await tap(find.text(strings.deletePermanently));
      expect(gateway.deletionCodes, ['challenge1:0000', 'challenge2:123456']);
      expect(auth.isAuthenticated, isFalse);
      expect(find.byKey(const ValueKey('guest-home')), findsOneWidget);
    });

    testWidgets(
      'account opens both legal documents in $language and preserves the profile',
      (tester) async {
        tester.view.physicalSize = Size(width, 680);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final gateway = _ProfileGateway();
        final auth = await _authenticatedController();
        final controller = AccountSummaryController(gateway: gateway);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          AuthScope(
            controller: auth,
            child: MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              locale: Locale(language),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              onGenerateRoute: AppRouter.onGenerateRoute,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(width < 400 ? 1.5 : 1),
                ),
                child: child!,
              ),
              home: AccountPage(controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final account = tester.element(find.byType(AccountPage));
        final ar = language == 'ar';
        for (final (title, lastHeading) in [
          (
            ar ? 'سياسة الخصوصية' : 'Privacy Policy',
            ar ? 'حقوقك وتقديم الشكاوى' : 'Your rights and complaints',
          ),
          (
            ar ? 'الشروط والأحكام' : 'Terms and Conditions',
            ar ? 'التعديلات والنزاعات' : 'Changes and disputes',
          ),
        ]) {
          await tester.scrollUntilVisible(
            find.text(title),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
          final header = tester.element(find.text(title));
          expect(
            Directionality.of(header),
            ar ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(
            Theme.of(header).brightness,
            mode == ThemeMode.dark ? Brightness.dark : Brightness.light,
          );
          expect(find.text('thuraya.rd@gmail.com'), findsOneWidget);
          await tester.ensureVisible(find.text(lastHeading));
          await tester.pumpAndSettle();
          expect(find.text(lastHeading).hitTestable(), findsOneWidget);
          final strings = AppLocalizations.of(header);
          if (title == strings.termsAndConditions) {
            final policyLink = find.text(strings.privacyPolicy);
            await tester.ensureVisible(policyLink);
            await tester.pumpAndSettle();
            await tester.tap(policyLink);
            await tester.pumpAndSettle();
            expect(find.text(strings.privacyIntro), findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(policyLink.hitTestable(), findsOneWidget);
          }
          await tester.tap(find.byKey(const ValueKey('profile-page-back')));
          await tester.pumpAndSettle();
          expect(tester.element(find.byType(AccountPage)), same(account));
        }
        expect(gateway.summaryRequests, 1);
        expect(auth.isAuthenticated, isTrue);
      },
    );
  }

  testWidgets('account summary is Arabic, useful, and never exposes UserId', (
    tester,
  ) async {
    final gateway = _ProfileGateway();
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: AccountPage(
          controller: AccountSummaryController(gateway: gateway),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('account-summary')), findsOneWidget);
    expect(find.text('سارة محمد'), findsOneWidget);
    expect(find.text('البريد الإلكتروني موثّق'), findsOneWidget);
    expect(find.text('3 مراجعة'), findsOneWidget);
    expect(find.text('بياناتي'), findsOneWidget);
    expect(find.text('مفضلاتي'), findsOneWidget);
    expect(find.text('مراجعاتي'), findsOneWidget);
    expect(find.text('917'), findsNothing);
    expect(
      Directionality.of(tester.element(find.text('سارة محمد'))),
      TextDirection.rtl,
    );
  });

  testWidgets('details displays friendly optional data and membership year', (
    tester,
  ) async {
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(
          controller: ProfileDetailsController(gateway: _ProfileGateway()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('profile-details-content')),
      findsOneWidget,
    );
    expect(find.text('سارة محمد'), findsOneWidget);
    expect(find.text('عضو منذ 2024'), findsOneWidget);
    expect(find.text('917'), findsNothing);
    expect(find.textContaining('2024-'), findsNothing);
  });

  testWidgets('unverified profile can request a verification email', (
    tester,
  ) async {
    final gateway = _ProfileGateway(verified: false);
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(
          controller: ProfileDetailsController(gateway: gateway),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بحاجة إلى توثيق'), findsOneWidget);
    expect(find.text('توثيق البريد الإلكتروني'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verify-email-button')));
    await tester.pump();

    expect(gateway.verificationRequests, 1);
    expect(find.textContaining('تم إرسال رسالة التوثيق'), findsOneWidget);
  });

  testWidgets('name can be edited from the profile page', (tester) async {
    final gateway = _ProfileGateway();
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(
          controller: ProfileDetailsController(gateway: gateway),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile-edit-name')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('profile-edit-input')),
      'سارة الجديدة',
    );
    await tester.tap(find.byKey(const ValueKey('profile-edit-save')));
    await tester.pumpAndSettle();

    expect(gateway.updatedNames, ['سارة الجديدة']);
    expect(auth.user?.name, 'سارة الجديدة');
  });

  testWidgets('profile refreshes verification status when app resumes', (
    tester,
  ) async {
    final gateway = _ProfileGateway(verified: false);
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(
          controller: ProfileDetailsController(gateway: gateway),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('verify-email-button')), findsOneWidget);

    gateway.verified = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('موثّق'), findsWidgets);
    expect(find.byKey(const ValueKey('verify-email-button')), findsNothing);
  });

  testWidgets('favorites use real fields and removal executes once', (
    tester,
  ) async {
    final gateway = _ProfileGateway();
    final removedIds = <int>[];
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileFavoritesPage(
          controller: FavoritesController(
            gateway: gateway,
            favoriteRemover: (id) async => removedIds.add(id),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مائدة الرياض'), findsOneWidget);
    expect(find.text('نجمة ثريا'), findsOneWidget);
    expect(find.text('4.0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('favorite-42')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('restaurant-details-test-page')),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('favorite-remove-42')));
    await tester.pumpAndSettle();
    expect(removedIds, isEmpty);
    await tester.tap(
      find.byKey(const ValueKey('profile-confirm-favorite-removal')),
    );
    await tester.pumpAndSettle();

    expect(removedIds, [42]);
    expect(find.byKey(const ValueKey('favorites-empty')), findsOneWidget);
  });

  testWidgets('reviews show restaurant, normalized rating, comment, and date', (
    tester,
  ) async {
    final auth = await _authenticatedController();
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileReviewsPage(
          controller: ReviewsController(gateway: _ProfileGateway()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-reviews-list')), findsOneWidget);
    expect(find.text('مائدة الرياض'), findsOneWidget);
    expect(find.text('5.0'), findsOneWidget);
    expect(find.text('تجربة جميلة وخدمة ممتازة'), findsOneWidget);
    expect(find.text('502'), findsNothing);
  });

  testWidgets(
    'Account switches both ways, keeps its state, and preserves the language on logout',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final locale = AppLocaleController();
      addTearDown(locale.dispose);
      final auth = await _authenticatedController();
      addTearDown(auth.dispose);
      final gateway = _ProfileGateway();
      final controller = AccountSummaryController(gateway: gateway);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _ProfileTestApp(
          auth: auth,
          localeController: locale,
          startInAccount: true,
          child: AccountPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      final account = find.byKey(const ValueKey('account-page'));
      final accountElement = tester.element(account);
      expect(Directionality.of(accountElement), TextDirection.rtl);

      Future<void> choose(String code) async {
        final toggle = find.byKey(ValueKey('account-language-$code'));
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }

      await choose('en');
      expect(tester.element(account), same(accountElement));
      expect(Directionality.of(accountElement), TextDirection.ltr);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('My favorites'), findsOneWidget);
      await choose('ar');
      expect(Directionality.of(accountElement), TextDirection.rtl);
      expect(find.text('اللغة'), findsOneWidget);
      expect(gateway.summaryRequests, 1);
      expect(auth.isAuthenticated, isTrue);

      final logOut = find.byKey(const ValueKey('account-logout'));
      await tester.ensureVisible(logOut);
      await tester.tap(logOut);
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isTrue);
      await tester.tap(find.byKey(const ValueKey('account-confirm-logout')));
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isFalse);
      expect(find.byKey(const ValueKey('profile-test-home')), findsOneWidget);
      final laterLaunch = AppLocaleController();
      addTearDown(laterLaunch.dispose);
      await laterLaunch.restore();
      expect(laterLaunch.value, const Locale('ar'));
    },
  );

  testWidgets('email change waits for the verified address from the server', (
    tester,
  ) async {
    final auth = await _authenticatedController();
    final gateway = _ProfileGateway();
    final controller = ProfileDetailsController(gateway: gateway);
    addTearDown(auth.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await _editProfileField(tester, 'email', 'new@example.com');
    expect(gateway.emailRequests, ['new@example.com']);
    expect(auth.user?.email, 'sara@example.com');
    expect(find.byKey(const ValueKey('profile-email-sheet')), findsOneWidget);
    final check = find.byKey(const ValueKey('profile-check-email'));
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.textContaining('لم يصل تأكيد التوثيق'), findsOneWidget);
    expect(auth.user?.email, 'sara@example.com');
    gateway.email = 'new@example.com';
    gateway.pendingEmail = null;
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-email-sheet')), findsNothing);
    expect(auth.user?.email, 'new@example.com');
  });

  testWidgets(
    'phone verification keeps the confirmed number through an invalid code',
    (tester) async {
      final auth = await _authenticatedController();
      final gateway = _ProfileGateway()..phone = '+966500000000';
      final controller = ProfileDetailsController(gateway: gateway);
      addTearDown(auth.dispose);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _ProfileTestApp(
          auth: auth,
          child: ProfileDetailsPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      await _editProfileField(tester, 'phone', '+966551234567');
      expect(gateway.phoneRequests, ['+966551234567']);
      expect(auth.user?.phoneNumber, '+966500000000');
      final input = find.byKey(const ValueKey('profile-phone-code'));
      final submit = find.byKey(const ValueKey('profile-verify-phone'));
      await tester.enterText(input, '1234');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.textContaining('الرمز غير صحيح'), findsOneWidget);
      expect(auth.user?.phoneNumber, '+966500000000');
      await tester.enterText(input, '9999');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('profile-phone-sheet')), findsNothing);
      expect(auth.user?.phoneNumber, '+966551234567');
    },
  );

  testWidgets('phone change respects the resend interval returned by a 429', (
    tester,
  ) async {
    final auth = await _authenticatedController();
    final gateway = _ProfileGateway()..phone = '+966500000000';
    final controller = ProfileDetailsController(gateway: gateway);
    addTearDown(auth.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileDetailsPage(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await _editProfileField(tester, 'phone', '+966551234567');
    gateway.limitResend = true;
    final resend = find.byKey(const ValueKey('profile-resend-verification'));
    await tester.ensureVisible(resend);
    await tester.tap(resend);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(resend).onPressed, isNull);
    expect(find.textContaining('إعادة إرسال الرمز بعد'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('profile-verify-phone')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'an expired phone challenge offers resend and does not submit the stale code',
    (tester) async {
      final auth = await _authenticatedController();
      final gateway = _ProfileGateway()
        ..pendingPhone = PendingContactChangeDto(
          value: '+966551234567',
          expiresAtUtc: DateTime.utc(2020),
          resendAvailableAtUtc: null,
          attemptCount: 0,
        );
      final controller = ProfileDetailsController(gateway: gateway);
      addTearDown(auth.dispose);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _ProfileTestApp(
          auth: auth,
          child: ProfileDetailsPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('profile-open-phone'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final submit = find.byKey(const ValueKey('profile-verify-phone'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(
        find.byKey(const ValueKey('profile-resend-verification')),
      );
      await tester.pumpAndSettle();
      expect(gateway.phoneRequests, ['+966551234567']);
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    },
  );

  testWidgets('existing reviews can be edited with an optional comment', (
    tester,
  ) async {
    final auth = await _authenticatedController();
    final gateway = _ProfileGateway()..reviewComment = null;
    final controller = ReviewsController(
      gateway: gateway,
      reviewUpdater: (review, stars, comment, allowAi) async {
        expect(allowAi, isFalse);
        expect(review.reviewId, 502);
        gateway.reviewRating = stars;
        gateway.reviewComment = comment;
        return true;
      },
    );
    addTearDown(auth.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _ProfileTestApp(
        auth: auth,
        child: ProfileReviewsPage(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('تجربة جميلة وخدمة ممتازة'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('profile-edit-review-502')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-star-4')));
    await tester.enterText(
      find.byKey(const ValueKey('review-comment-field')),
      'مراجعة محدّثة',
    );
    final save = find.byKey(const ValueKey('review-submit-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('مراجعة محدّثة'), findsOneWidget);
    expect(find.text('4.0'), findsOneWidget);
  });
}

Future<void> _editProfileField(
  WidgetTester tester,
  String field,
  String value,
) async {
  final edit = find.byKey(ValueKey('profile-edit-$field'));
  await tester.ensureVisible(edit);
  await tester.tap(edit);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('profile-edit-input')),
    value,
  );
  await tester.tap(find.byKey(const ValueKey('profile-edit-save')));
  await tester.pumpAndSettle();
}

Future<AuthSessionController> _authenticatedController() async {
  final now = DateTime.utc(2026, 9, 9, 12);
  final session = AuthSession(
    user: const AuthUser(
      id: 917,
      name: 'سارة محمد',
      email: 'sara@example.com',
      phoneNumber: '+966500000000',
      role: 'User',
    ),
    accessToken: 'access',
    refreshToken: 'refresh',
    accessTokenExpiresAtUtc: now.add(const Duration(hours: 1)),
    refreshTokenExpiresAtUtc: now.add(const Duration(days: 30)),
  );
  final controller = AuthSessionController(
    authGateway: _AuthGateway(),
    sessionStore: _SessionStore(session),
    now: () => now,
  );
  await controller.restoreSession();
  return controller;
}

class _ProfileTestApp extends StatelessWidget {
  const _ProfileTestApp({
    required this.auth,
    required this.child,
    this.localeController,
    this.startInAccount = false,
  });

  final AuthSessionController auth;
  final Widget child;
  final AppLocaleController? localeController;
  final bool startInAccount;

  @override
  Widget build(BuildContext context) => AuthScope(
    controller: auth,
    child: localeController == null
        ? _app(const Locale('ar'))
        : AppLocaleScope(
            controller: localeController!,
            child: ValueListenableBuilder<Locale?>(
              valueListenable: localeController!,
              builder: (_, locale, _) => _app(locale ?? const Locale('ar')),
            ),
          ),
  );

  Widget _app(Locale locale) => MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    initialRoute: startInAccount ? AppRouteNames.account : null,
    home: startInAccount
        ? const Scaffold(key: ValueKey('profile-test-home'))
        : child,
    routes: {if (startInAccount) AppRouteNames.account: (_) => child},
    onGenerateRoute: (settings) {
      if (Uri.tryParse(settings.name ?? '')?.path ==
          AppRouteNames.restaurantDetails) {
        return MaterialPageRoute<void>(
          builder: (_) =>
              const Scaffold(key: ValueKey('restaurant-details-test-page')),
          settings: settings,
        );
      }
      return null;
    },
  );
}

class _ProfileGateway implements ProfileGateway {
  _ProfileGateway({this.verified = true});

  bool verified;
  int verificationRequests = 0;
  int summaryRequests = 0;
  String name = 'سارة محمد';
  String email = 'sara@example.com';
  String? phone;
  int reviewRating = 5;
  String? reviewComment = 'تجربة جميلة وخدمة ممتازة';
  PendingContactChangeDto? pendingEmail;
  PendingContactChangeDto? pendingPhone;
  final List<String> updatedNames = [];
  final List<String> emailRequests = [];
  final List<String> phoneRequests = [];
  bool limitResend = false;
  int deletionRequests = 0;
  final deletionCodes = <String>[];

  @override
  Future<DeletionChallenge> requestDeletion() async => DeletionChallenge(
    'challenge${++deletionRequests}',
    PendingContactChangeDto(
      value: '0000',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      resendAvailableAtUtc: null,
      attemptCount: 0,
    ),
  );

  @override
  Future<void> deleteAccount(String challenge, String otp) async {
    deletionCodes.add('$challenge:$otp');
    if (otp != '123456') throw const ApiException('Invalid', statusCode: 400);
  }

  @override
  Future<ProfileSummaryDto> getSummary() async {
    summaryRequests++;
    return ProfileSummaryDto(
      userId: 917,
      name: 'سارة محمد',
      phoneNumber: '+966500000000',
      email: 'sara@example.com',
      isEmailVerified: verified,
      reviewCount: 3,
    );
  }

  @override
  Future<UserProfileDto> getDetails() async => UserProfileDto(
    userId: 917,
    name: name,
    phoneNumber: phone,
    isPhoneVerified: true,
    email: email,
    isEmailVerified: verified,
    createdAtUtc: DateTime.utc(2024, 3, 2),
    emailVerifiedAtUtc: verified ? DateTime.utc(2024, 3, 3) : null,
    emailVerificationResendAvailableAtUtc: null,
    pendingEmailChange: pendingEmail,
    pendingPhoneChange: pendingPhone,
  );

  @override
  Future<UserProfileDto> updateName(String name) {
    updatedNames.add(name);
    this.name = name;
    return getDetails();
  }

  @override
  Future<PendingContactChangeDto> requestEmailChange(String email) async {
    emailRequests.add(email);
    return pendingEmail = PendingContactChangeDto(
      value: email,
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 30)),
      resendAvailableAtUtc: null,
      attemptCount: 0,
    );
  }

  @override
  Future<UserProfileDto> cancelEmailChange() => getDetails();

  @override
  Future<PendingContactChangeDto> requestPhoneChange(String phoneNumber) async {
    phoneRequests.add(phoneNumber);
    if (limitResend) {
      throw const ApiException(
        'limited',
        statusCode: 429,
        retryAfterSeconds: 45,
      );
    }
    return pendingPhone = PendingContactChangeDto(
      value: phoneNumber,
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
      resendAvailableAtUtc: null,
      attemptCount: 0,
    );
  }

  @override
  Future<UserProfileDto> verifyPhoneChange(String otp) {
    if (otp != '9999') {
      throw const ApiException(
        'Phone verification failed',
        statusCode: 400,
        errors: ['Verification code is invalid.'],
      );
    }
    phone = pendingPhone!.value;
    pendingPhone = null;
    return getDetails();
  }

  @override
  Future<UserProfileDto> cancelPhoneChange() => getDetails();

  @override
  Future<EmailVerificationDto> requestEmailVerification() async {
    verificationRequests++;
    return EmailVerificationDto(
      email: 'sara@example.com',
      isEmailVerified: false,
      tokenExpiresAtUtc: DateTime.now().toUtc().add(
        const Duration(minutes: 30),
      ),
      resendAvailableAtUtc: DateTime.now().toUtc().add(
        const Duration(minutes: 1),
      ),
      emailVerifiedAtUtc: null,
    );
  }

  @override
  Future<List<ProfileFavoriteRestaurantDto>> getFavorites() async => const [
    ProfileFavoriteRestaurantDto(
      restaurantId: 42,
      nameEn: 'Riyadh Table',
      nameAr: 'مائدة الرياض',
      mainPhotoUrl: null,
      userRatingAverage: 4,
      priceLevelId: 2,
      priceLevelName: 'Medium',
      neighborhoodId: 7,
      neighborhoodNameAr: 'العليا',
      neighborhoodNameEn: 'Olaya',
      hasThurayaStar: true,
    ),
  ];

  @override
  Future<List<ProfileReviewDto>> getReviews() async => [
    ProfileReviewDto(
      reviewId: 502,
      restaurantId: 42,
      restaurantNameEn: 'Riyadh Table',
      restaurantNameAr: 'مائدة الرياض',
      restaurantMainPhotoUrl: null,
      rating: reviewRating,
      comment: reviewComment,
      createdAtUtc: DateTime.utc(2026, 9, 1),
      updatedAtUtc: null,
    ),
  ];
}

class _SessionStore implements AuthSessionStore {
  _SessionStore(this.session);
  AuthSession? session;

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> write(AuthSession session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}

class _AuthGateway implements AuthGateway {
  @override
  Future<AuthResponse> completeRegistration({
    required String phoneNumber,
    required String name,
    required String email,
  }) => throw UnimplementedError();

  @override
  Future<AuthResponse> loginWithPhone(String phoneNumber) =>
      throw UnimplementedError();

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  Future<AuthResponse> refresh(String refreshToken) =>
      throw UnimplementedError();
}
