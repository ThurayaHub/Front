import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/auth_service.dart';
import 'package:thuraya/core/auth/auth_session_controller.dart';
import 'package:thuraya/core/auth/auth_session_store.dart';
import 'package:thuraya/core/auth/models/auth_models.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/routing/app_router.dart';
import 'package:thuraya/core/theme/app_theme.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('an existing code can be checked while sends are limited', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gateway = _LoginGateway(isNewUser: false)
      ..sendError = const ApiException(
        'limited',
        statusCode: 429,
        retryAfterSeconds: 86400,
      )
      ..verifyError = const ApiException(
        'limited',
        statusCode: 429,
        retryAfterSeconds: 600,
      );
    final controller = _controller(gateway);
    await tester.pumpWidget(
      _LoginTestApp(controller: controller, locale: const Locale('en')),
    );
    Future<void> tap(String key) async {
      final button = find.byKey(ValueKey(key));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('open-login');
    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0500000000',
    );
    await tap('login-submit');
    await tap('otp-use-existing');
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tap('otp-submit');
    expect(find.textContaining('Try again in'), findsOneWidget);
    expect(find.textContaining('Resend code in'), findsOneWidget);
    await tap('otp-submit');
    expect(gateway.requestedPhones, hasLength(1));
    expect(gateway.verifiedPhones, hasLength(1));
    expect(controller.isAuthenticated, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('English resend countdown leaves code verification available', (
    tester,
  ) async {
    final gateway = _LoginGateway(isNewUser: false)..resendSeconds = 45;
    final controller = _controller(gateway);
    await tester.pumpWidget(
      _LoginTestApp(
        controller: controller,
        locale: const Locale('en'),
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0500000000',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    final resend = find.byKey(const ValueKey('otp-resend'));
    expect(tester.widget<TextButton>(resend).onPressed, isNull);
    expect(find.textContaining('Resend code in'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();
    expect(controller.isAuthenticated, isTrue);
    expect(gateway.requestedPhones, ['0500000000']);
  });

  testWidgets(
    'Arabic login handles 429 without requesting a second SMS or blocking a different phone',
    (tester) async {
      final gateway = _LoginGateway(isNewUser: false)
        ..sendError = const ApiException(
          'limited',
          statusCode: 429,
          retryAfterSeconds: 90,
        );
      final controller = _controller(gateway);
      await tester.pumpWidget(_LoginTestApp(controller: controller));
      await tester.tap(find.byKey(const ValueKey('open-login')));
      await tester.pumpAndSettle();
      final phone = find.byKey(const ValueKey('login-phone'));
      final submit = find.byKey(const ValueKey('login-submit'));
      await tester.enterText(phone, '0500000000');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.textContaining('حاول مرة أخرى بعد'), findsOneWidget);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(gateway.requestedPhones, ['0500000000']);
      gateway.sendError = null;
      await tester.enterText(phone, '0511111111');
      await tester.pump();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(gateway.requestedPhones, ['0500000000', '0511111111']);
      expect(find.byKey(const ValueKey('login-otp-step')), findsOneWidget);
      gateway.sendError = const ApiException(
        'limited',
        statusCode: 429,
        retryAfterSeconds: 50,
      );
      final resend = find.byKey(const ValueKey('otp-resend'));
      await tester.ensureVisible(resend);
      await tester.tap(resend);
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(resend).onPressed, isNull);
      expect(find.textContaining('إعادة إرسال الرمز بعد'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'guests can read both documents without losing their phone entry',
    (tester) async {
      final controller = _controller(_LoginGateway(isNewUser: false));
      await tester.pumpWidget(_LoginTestApp(controller: controller));
      await tester.tap(find.byKey(const ValueKey('open-login')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('login-phone')),
        '0500000000',
      );
      for (final title in ['سياسة الخصوصية', 'الشروط والأحكام']) {
        await tester.ensureVisible(find.text(title));
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.text('thuraya.rd@gmail.com'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('profile-page-back')));
        await tester.pumpAndSettle();
        expect(find.text('0500000000'), findsOneWidget);
        expect(controller.isAuthenticated, isFalse);
      }
    },
  );

  testWidgets('logs in an existing phone user and returns to the caller', (
    tester,
  ) async {
    final gateway = _LoginGateway(isNewUser: false);
    final controller = _controller(gateway);
    await tester.pumpWidget(_LoginTestApp(controller: controller));

    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(
      find.byKey(const ValueKey('authentication-thuraya-logo')),
      findsOneWidget,
    );
    expect(find.byType(ThurayaLogo), findsOneWidget);
    expect(find.text('مرحباً بك في ثريا'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('تسجيل الدخول'))),
      TextDirection.rtl,
    );

    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0500000000',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-otp-step')), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();

    expect(gateway.requestedPhones, ['0500000000']);
    expect(gateway.verifiedPhones, [('0500000000', '123456')]);
    expect(controller.isAuthenticated, isTrue);
    expect(find.byKey(const ValueKey('login-page')), findsNothing);
  });

  testWidgets('completes the backend registration flow for a new phone', (
    tester,
  ) async {
    final gateway = _LoginGateway(isNewUser: true);
    final controller = _controller(gateway);
    await tester.pumpWidget(_LoginTestApp(controller: controller));
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0511111111',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('login-registration-step')),
      findsOneWidget,
    );
    expect(find.byType(ThurayaLogo), findsOneWidget);
    expect(find.text('مرحباً بك في ثريا'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('registration-name')),
      'مستخدم ثريا',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'new@example.com',
    );
    final agreement = find.byKey(const ValueKey('registration-agreement'));
    expect(tester.widget<CheckboxListTile>(agreement).value, isFalse);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(gateway.registration, isNull);
    expect(find.text('يرجى تحديد خانة الموافقة للمتابعة.'), findsOneWidget);
    await tester.ensureVisible(agreement);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('أوافق على سياسة الخصوصية والشروط والأحكام'),
      findsOneWidget,
    );
    await tester.tap(agreement);
    await tester.pumpAndSettle();
    expect(find.text('يرجى تحديد خانة الموافقة للمتابعة.'), findsNothing);
    for (final title in ['سياسة الخصوصية', 'الشروط والأحكام']) {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('profile-page-back')));
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(agreement).value, isTrue);
    }
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-submit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(gateway.registration, (
      '0511111111',
      'مستخدم ثريا',
      'new@example.com',
    ));
    expect(controller.isAuthenticated, isTrue);
    expect(find.byKey(const ValueKey('login-page')), findsNothing);
  });

  testWidgets('registration links preserve details and consent in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final gateway = _LoginGateway(isNewUser: true);
    final controller = _controller(gateway);
    await tester.pumpWidget(
      _LoginTestApp(
        controller: controller,
        locale: const Locale('en'),
        themeMode: ThemeMode.dark,
      ),
    );
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> verify(String phone) async {
      await tester.enterText(find.byKey(const ValueKey('login-phone')), phone);
      await tap(find.byKey(const ValueKey('login-submit')));
      await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
      await tap(find.byKey(const ValueKey('otp-submit')));
    }

    await tap(find.byKey(const ValueKey('open-login')));
    await verify('0511111111');
    await tester.enterText(
      find.byKey(const ValueKey('registration-name')),
      'Sara',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'sara@example.com',
    );
    final agreement = find.byKey(const ValueKey('registration-agreement'));
    bool isChecked() => tester.widget<CheckboxListTile>(agreement).value!;
    expect(Theme.of(tester.element(agreement)).brightness, Brightness.dark);
    expect(isChecked(), isFalse);
    await tap(find.byKey(const ValueKey('registration-submit')));
    expect(
      find.text('Please check the box to agree and continue.'),
      findsOneWidget,
    );
    expect(gateway.registration, isNull);
    for (final (link, heading) in [
      ('Privacy Policy', 'What you share when you browse'),
      ('Terms and Conditions', 'Using Thuraya'),
    ]) {
      final checked = isChecked();
      await tap(find.text(link));
      expect(find.text(heading), findsOneWidget);
      await tap(find.byKey(const ValueKey('profile-page-back')));
      expect(isChecked(), checked);
      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('sara@example.com'), findsOneWidget);
      await tap(agreement);
    }
    expect(isChecked(), isFalse);
    await tap(find.byKey(const ValueKey('registration-submit')));
    expect(gateway.registration, isNull);
    await tap(agreement);
    expect(isChecked(), isTrue);
    await tap(find.byKey(const ValueKey('registration-change-phone')));
    await verify('0522222222');
    expect(isChecked(), isFalse);
    expect(controller.isAuthenticated, isFalse);
  });

  testWidgets('branded authentication header fits a compact phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _controller(_LoginGateway(isNewUser: false));
    await tester.pumpWidget(_LoginTestApp(controller: controller));
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();

    final logo = tester.widget<ThurayaLogo>(find.byType(ThurayaLogo));
    expect(logo.height, 88);
    expect(find.text('مرحباً بك في ثريا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('limits registration fields and validates Saudi phone format', (
    tester,
  ) async {
    final gateway = _LoginGateway(isNewUser: true);
    final controller = _controller(gateway);
    await tester.pumpWidget(_LoginTestApp(controller: controller));
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();

    final phoneField = find.byKey(const ValueKey('login-phone'));
    final phoneWidget = tester.widget<TextField>(
      find.descendant(of: phoneField, matching: find.byType(TextField)),
    );
    expect(phoneWidget.decoration?.hintText, '05XXXXXXXX');

    await tester.enterText(phoneField, '061234567890');
    expect(phoneWidget.controller?.text, '0612345678');
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();
    expect(
      find.text('أدخل رقم جوال سعودي صحيحاً من 10 أرقام يبدأ بـ 05'),
      findsOneWidget,
    );
    expect(gateway.loggedInPhones, isEmpty);

    await tester.enterText(phoneField, '0512345678');
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();

    final longName = List.filled(50, 'ن').join();
    final longEmail = '${List.filled(60, 'a').join()}@example.com';
    final nameField = find.byKey(const ValueKey('registration-name'));
    final emailField = find.byKey(const ValueKey('registration-email'));
    await tester.enterText(nameField, longName);
    await tester.enterText(emailField, longEmail);

    final nameWidget = tester.widget<TextField>(
      find.descendant(of: nameField, matching: find.byType(TextField)),
    );
    final emailWidget = tester.widget<TextField>(
      find.descendant(of: emailField, matching: find.byType(TextField)),
    );
    expect(nameWidget.controller?.text.length, 40);
    expect(emailWidget.controller?.text.length, 60);
  });

  testWidgets('rejects invalid registration name and email characters', (
    tester,
  ) async {
    final gateway = _LoginGateway(isNewUser: true);
    final controller = _controller(gateway);
    await tester.pumpWidget(_LoginTestApp(controller: controller));
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0512345678',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();

    final nameField = find.byKey(const ValueKey('registration-name'));
    final emailField = find.byKey(const ValueKey('registration-email'));
    await tester.enterText(nameField, 'يتيريريروينين 👍👍');
    await tester.enterText(emailField, '👍👍👍👍');

    final nameWidget = tester.widget<TextField>(
      find.descendant(of: nameField, matching: find.byType(TextField)),
    );
    final emailWidget = tester.widget<TextField>(
      find.descendant(of: emailField, matching: find.byType(TextField)),
    );
    expect(nameWidget.controller?.text, 'يتيريريروينين ');
    expect(emailWidget.controller?.text, isEmpty);

    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pump();

    expect(
      find.text('يقبل الاسم الحروف العربية أو الإنجليزية والمسافات فقط'),
      findsOneWidget,
    );
    expect(
      find.text('البريد الإلكتروني يحتوي على أحرف غير صالحة'),
      findsOneWidget,
    );
    expect(gateway.registration, isNull);
  });

  testWidgets('shows a localized error when registration email is in use', (
    tester,
  ) async {
    final gateway = _LoginGateway(
      isNewUser: true,
      registrationError: const ApiException(
        'Registration could not be completed.',
        statusCode: 409,
      ),
    );
    final controller = _controller(gateway);
    await tester.pumpWidget(_LoginTestApp(controller: controller));
    await tester.tap(find.byKey(const ValueKey('open-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0512345678',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('registration-name')),
      'مستخدم ثريا',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'x@x.com',
    );
    final agreement = find.byKey(const ValueKey('registration-agreement'));
    await tester.ensureVisible(agreement);
    await tester.pumpAndSettle();
    await tester.tap(agreement);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pump();

    expect(find.text('البريد الإلكتروني مستخدم بالفعل'), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(agreement).value, isTrue);
    expect(find.text('Registration could not be completed.'), findsNothing);
    expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
  });
}

AuthSessionController _controller(_LoginGateway gateway) {
  return AuthSessionController(
    authGateway: gateway,
    phoneOtpGateway: gateway,
    sessionStore: _LoginSessionStore(),
    now: () => DateTime.utc(2026, 9, 8, 12),
  );
}

class _LoginTestApp extends StatelessWidget {
  const _LoginTestApp({
    required this.controller,
    this.locale = const Locale('ar'),
    this.themeMode = ThemeMode.light,
  });

  final AuthSessionController controller;
  final Locale locale;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: controller,
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('open-login'),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRouteNames.login),
              child: const Text('Open'),
            ),
          ),
        ),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}

class _LoginGateway
    implements AuthGateway, PhoneOtpGateway, OtpRegistrationGateway {
  _LoginGateway({required this.isNewUser, this.registrationError});

  final bool isNewUser;
  final ApiException? registrationError;
  ApiException? sendError;
  ApiException? verifyError;
  int resendSeconds = 0;
  final List<String> loggedInPhones = [];
  final List<String> requestedPhones = [];
  final List<(String, String)> verifiedPhones = [];
  (String, String, String)? registration;

  AuthResponse get _authenticatedResponse => AuthResponse(
    isNewUser: false,
    user: const AuthUser(
      id: 11,
      name: 'مستخدم ثريا',
      email: 'new@example.com',
      phoneNumber: '+966511111111',
      role: 'User',
    ),
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    accessTokenExpiresAtUtc: DateTime.utc(2026, 9, 8, 12, 15),
    refreshTokenExpiresAtUtc: DateTime.utc(2026, 10, 8, 12),
  );

  @override
  Future<AuthResponse> loginWithPhone(String phoneNumber) async {
    loggedInPhones.add(phoneNumber);
    if (!isNewUser) {
      return _authenticatedResponse;
    }
    return const AuthResponse(
      isNewUser: true,
      user: null,
      accessToken: null,
      refreshToken: null,
      accessTokenExpiresAtUtc: null,
      refreshTokenExpiresAtUtc: null,
    );
  }

  @override
  Future<PhoneOtpChallenge> requestPhoneOtp(String phoneNumber) async {
    requestedPhones.add(phoneNumber);
    if (sendError != null) throw sendError!;
    return PhoneOtpChallenge(
      resendAvailableAtUtc: DateTime.now().toUtc().add(
        Duration(seconds: resendSeconds),
      ),
    );
  }

  @override
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    verifiedPhones.add((phoneNumber, otp));
    if (verifyError != null) throw verifyError!;
    if (!isNewUser) {
      return _authenticatedResponse;
    }
    return const AuthResponse(
      isNewUser: true,
      user: null,
      accessToken: null,
      refreshToken: null,
      accessTokenExpiresAtUtc: null,
      refreshTokenExpiresAtUtc: null,
      registrationToken: 'registration-token',
    );
  }

  @override
  Future<AuthResponse> completeRegistration({
    required String phoneNumber,
    required String name,
    required String email,
  }) async {
    if (registrationError != null) {
      throw registrationError!;
    }
    registration = (phoneNumber, name, email);
    return _authenticatedResponse;
  }

  @override
  Future<AuthResponse> completeVerifiedRegistration({
    required String phoneNumber,
    required String name,
    required String email,
    required String registrationToken,
  }) async {
    if (registrationError != null) {
      throw registrationError!;
    }
    expect(registrationToken, 'registration-token');
    registration = (phoneNumber, name, email);
    return _authenticatedResponse;
  }

  @override
  Future<AuthResponse> refresh(String refreshToken) async {
    return _authenticatedResponse;
  }

  @override
  Future<void> logout(String refreshToken) async {}
}

class _LoginSessionStore implements AuthSessionStore {
  @override
  Future<AuthSession?> read() async => null;

  @override
  Future<void> write(AuthSession session) async {}

  @override
  Future<void> clear() async {}
}
