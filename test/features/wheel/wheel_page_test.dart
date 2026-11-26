import 'dart:async';
import 'dart:math' as math;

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
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/features/wheel/models/wheel_models.dart';
import 'package:thuraya/features/wheel/presentation/wheel_page.dart';
import 'package:thuraya/features/wheel/presentation/widgets/dynamic_wheel.dart';
import 'package:thuraya/features/wheel/presentation/widgets/wheel_result_reveal.dart';
import 'package:thuraya/features/wheel/services/wheel_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('login continues to Wheel and backend winner drives animation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = _authController();
    final gateway = _PageWheelGateway();

    await tester.pumpWidget(_wheelFlowApp(auth, gateway));
    await tester.tap(find.byKey(const ValueKey('navigation-wheel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-page')), findsOneWidget);
    expect(gateway.createCalls, 0);

    await tester.enterText(
      find.byKey(const ValueKey('login-phone')),
      '0500000000',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('login-otp')), '123456');
    await tester.tap(find.byKey(const ValueKey('otp-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('wheel-page')), findsOneWidget);
    expect(gateway.createCalls, 1);
    expect(gateway.options, isEmpty);
    expect(find.byKey(const ValueKey('wheel-empty-state')), findsOneWidget);
    expect(find.text('برجر'), findsNothing);
    expect(find.text('بيتزا'), findsNothing);
    expect(find.text('سوشي'), findsNothing);
    expect(find.text('قهوة'), findsNothing);

    await _openOptions(tester);
    await tester.enterText(
      find.byKey(const ValueKey('wheel-option-input')),
      '  شاي  ',
    );
    await tester.tap(find.byKey(const ValueKey('wheel-add-option')));
    await tester.pumpAndSettle();
    expect(gateway.options.last.text, 'شاي');
    expect(gateway.options.last.id, 100);

    await tester.enterText(
      find.byKey(const ValueKey('wheel-option-input')),
      'قهوة',
    );
    await tester.tap(find.byKey(const ValueKey('wheel-add-option')));
    await tester.pumpAndSettle();

    await _closeOptions(tester);
    gateway.spinCompleter = Completer();
    final spinButton = find.byKey(const ValueKey('wheel-spin-button'));
    await tester.ensureVisible(spinButton);
    await tester.pumpAndSettle();
    await tester.tap(spinButton);
    await tester.tap(find.byKey(const ValueKey('wheel-spin-button')));
    await tester.pump();
    expect(gateway.spinCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gateway.spinCompleter!.complete(gateway.resultFor(gateway.options[1]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3700));
    await tester.pumpAndSettle();

    expect(find.text('اختيارك هو'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('wheel-result-value')))
          .data,
      gateway.options[1].text,
    );
    final wheel = tester.widget<DynamicWheel>(find.byType(DynamicWheel));
    final normalized =
        (wheel.rotation % (2 * math.pi) + 2 * math.pi) % (2 * math.pi);
    final expected =
        (-(1.5) * (2 * math.pi / 2) % (2 * math.pi) + 2 * math.pi) %
        (2 * math.pi);
    expect(normalized, closeTo(expected, 0.0001));
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('Wheel follows ${locale.languageCode} direction', (
      tester,
    ) async {
      final auth = _authController();
      await auth.loginWithPhone('+966500000000');
      await tester.pumpWidget(
        _pageApp(auth, _PageWheelGateway(), locale: locale),
      );
      await tester.pumpAndSettle();

      final title = find.text(
        locale.languageCode == 'ar' ? 'خلّ العجلة تختار' : 'Decide with a spin',
      );
      expect(
        Directionality.of(tester.element(title)),
        locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }

  testWidgets(
    'empty-wheel add action stays above the dock on a compact phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 624);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = _authController();
      addTearDown(auth.dispose);
      await auth.loginWithPhone('+966500000000');
      await tester.pumpWidget(
        _pageApp(auth, _PageWheelGateway(), locale: const Locale('en')),
      );
      await tester.pumpAndSettle();
      final add = find.byKey(const ValueKey('wheel-manage-options'));
      final dock = find.byType(ThurayaBottomNavigationBar);
      expect(tester.getRect(add).bottom, lessThan(tester.getRect(dock).top));
      expect(find.byKey(const ValueKey('wheel-empty-state')), findsOneWidget);
      await _openOptions(tester);
      expect(find.byKey(const ValueKey('wheel-option-input')), findsOneWidget);
    },
  );

  testWidgets('dense wheel keeps full names available in management', (
    tester,
  ) async {
    const longName = 'مخبز الحي بالقرب من الحديقة والمقهى المختص';
    final gateway = _PageWheelGateway(
      initialOptions: [
        longName,
        for (var index = 1; index < 15; index++) 'Option $index',
      ],
    );
    await _prepareSpin(tester, gateway);
    final wheel = tester.widget<DynamicWheel>(find.byType(DynamicWheel));
    expect(DynamicWheel.usesNumbers(wheel.options.length, wheel.size), isTrue);
    await _openOptions(tester);
    expect(find.text(longName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'removes existing and newly added options and reloads saved changes',
    (tester) async {
      final auth = _authController();
      addTearDown(auth.dispose);
      await auth.loginWithPhone('+966500000000');
      final gateway = _PageWheelGateway(
        initialOptions: const ['Put this on the wheel', 'Keep this'],
      );
      Widget app() => _pageApp(auth, gateway, locale: const Locale('en'));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await _openOptions(tester);
      final input = find.byKey(const ValueKey('wheel-option-input'));
      final add = find.byKey(const ValueKey('wheel-add-option'));
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Enter an option name'), findsOneWidget);
      await tester.enterText(input, ' KEEP THIS ');
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('This option already exists'), findsOneWidget);
      await tester.enterText(input, 'A long custom option for dinner tonight');
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(
        find.text('A long custom option for dinner tonight'),
        findsOneWidget,
      );

      for (final id in [100, 102]) {
        final row = find.byKey(ValueKey('wheel-option-$id'));
        final remove = find.descendant(
          of: row,
          matching: find.byIcon(Icons.delete_outline_rounded),
        );
        await tester.ensureVisible(remove);
        await tester.tap(remove);
        await tester.pumpAndSettle();
        expect(gateway.removeCalls, id == 100 ? 0 : 1);
        await tester.tap(find.byKey(const ValueKey('wheel-confirm-remove')));
        await tester.pumpAndSettle();
        expect(row, findsNothing);
      }
      expect(gateway.removeCalls, 2);
      await _closeOptions(tester);
      expect(
        find.byKey(const ValueKey('wheel-option-count-1')),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await _openOptions(tester);
      expect(find.text('Keep this'), findsOneWidget);
      expect(find.byKey(const ValueKey('wheel-option-100')), findsNothing);
      expect(find.byKey(const ValueKey('wheel-option-102')), findsNothing);
      expect(gateway.createCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'uses the refreshed segment count for a newly discovered winner',
    (tester) async {
      final gateway = _PageWheelGateway(initialOptions: const ['A', 'B'])
        ..spinCompleter = Completer();
      await _prepareSpin(tester, gateway, reducedMotion: true);
      await tester.tap(find.byKey(const ValueKey('wheel-spin-button')));
      final added = await gateway.addOption(20, 'C');
      gateway.spinCompleter!.complete(gateway.resultFor(added));
      await tester.pumpAndSettle();
      final wheel = tester.widget<DynamicWheel>(find.byType(DynamicWheel));
      expect(wheel.options, ['A', 'B', 'C']);
      expect(wheel.rotation, closeTo(math.pi / 3, .0001));
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('wheel-result-value')))
            .data,
        'C',
      );
      expect(find.byKey(const ValueKey('wheel-reveal-logo')), findsNothing);
    },
  );

  testWidgets('failed removal keeps the option available for retry', (
    tester,
  ) async {
    final gateway = _PageWheelGateway(initialOptions: const ['First', 'Second'])
      ..removeError = const ApiException('Unavailable', statusCode: 500);
    await _prepareSpin(tester, gateway);
    await _openOptions(tester);
    final row = find.byKey(const ValueKey('wheel-option-100'));
    final remove = find.descendant(
      of: row,
      matching: find.byIcon(Icons.delete_outline_rounded),
    );
    Future<void> confirm() async {
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wheel-confirm-remove')));
      await tester.pumpAndSettle();
    }

    await confirm();
    expect(row, findsOneWidget);
    expect(gateway.options.first.isActive, isTrue);
    gateway.removeError = null;
    await confirm();
    expect(row, findsNothing);
    expect(gateway.options.first.isActive, isFalse);
  });

  testWidgets('shows a localized backend error and keeps wheel options', (
    tester,
  ) async {
    final auth = _authController();
    await auth.loginWithPhone('+966500000000');
    final gateway = _PageWheelGateway(initialOptions: const ['أ', 'ب'])
      ..spinError = const ApiException('Forbidden', statusCode: 403);
    await tester.pumpWidget(
      _pageApp(auth, gateway, locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    final spinButton = find.byKey(const ValueKey('wheel-spin-button'));
    await tester.ensureVisible(spinButton);
    await tester.pumpAndSettle();
    await tester.tap(spinButton);
    await tester.pumpAndSettle();

    expect(
      find.text('ليس لديك صلاحية للوصول إلى جلسة العجلة هذه.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wheel-option-count-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('wheel-result')), findsNothing);
  });

  testWidgets('reveals only after confirmation and the spin has landed', (
    tester,
  ) async {
    final gateway = _PageWheelGateway(initialOptions: const ['مطعم', 'مقهى'])
      ..spinCompleter = Completer();
    await _prepareSpin(tester, gateway);
    await tester.tap(find.byKey(const ValueKey('wheel-spin-button')));
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(WheelResultReveal), findsNothing);
    expect(gateway.spinCalls, 1);

    gateway.spinCompleter!.complete(gateway.resultFor(gateway.options[1]));
    await tester.pump();
    await tester.pump();
    final wheel = tester.widget<DynamicWheel>(find.byType(DynamicWheel));
    expect(wheel.rotationAnimation, isNotNull);
    await tester.pump(const Duration(milliseconds: 3399));
    expect(find.byType(WheelResultReveal), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    // Render the route on the next display frame after the spin completes.
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(WheelResultReveal), findsOneWidget);
    expect(
      tester.widget<WheelResultReveal>(find.byType(WheelResultReveal)).result,
      'مقهى',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wheel-result-dismiss')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(WheelResultReveal), findsNothing);
    expect(gateway.spinCalls, 1);
  });

  testWidgets(
    'spin again requests one new winner and replays even for the same result',
    (tester) async {
      final gateway = _PageWheelGateway(initialOptions: const ['مطعم', 'مقهى']);
      await _prepareSpin(tester, gateway);
      await tester.tap(find.byKey(const ValueKey('wheel-spin-button')));
      await tester.pumpAndSettle();
      expect(gateway.spinCalls, 1);
      await tester.tap(find.byKey(const ValueKey('wheel-result-spin-again')));
      await tester.pump();
      await tester.pump();
      expect(gateway.spinCalls, 2);
      expect(find.byType(WheelResultReveal), findsNothing);
      await tester.pump(const Duration(milliseconds: 3400));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 225));
      expect(find.byKey(const ValueKey('wheel-reveal-logo')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('wheel-result-value')), findsOneWidget);
      expect(gateway.spinCalls, 2);
      await tester.tap(find.byKey(const ValueKey('wheel-result-dismiss')));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'leaving while spinning cancels safely without a late result dialog',
    (tester) async {
      final gateway = _PageWheelGateway(initialOptions: const ['مطعم', 'مقهى']);
      await _prepareSpin(tester, gateway);
      await tester.tap(find.byKey(const ValueKey('wheel-spin-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(WheelResultReveal), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _openOptions(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('wheel-manage-options')));
  await tester.pumpAndSettle();
}

Future<void> _closeOptions(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.close_rounded));
  await tester.pumpAndSettle();
}

Future<void> _prepareSpin(
  WidgetTester tester,
  _PageWheelGateway gateway, {
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final auth = _authController();
  addTearDown(auth.dispose);
  await auth.loginWithPhone('+966500000000');
  await tester.pumpWidget(
    _pageApp(
      auth,
      gateway,
      locale: const Locale('ar'),
      reducedMotion: reducedMotion,
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const ValueKey('wheel-spin-button')));
  await tester.pumpAndSettle();
}

Widget _wheelFlowApp(AuthSessionController auth, _PageWheelGateway gateway) {
  return AuthScope(
    controller: auth,
    child: MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _delegates,
      home: const Scaffold(
        bottomNavigationBar: ThurayaBottomNavigationBar(
          selectedTab: ThurayaNavigationTab.home,
        ),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == AppRouteNames.wheel) {
          return MaterialPageRoute<void>(
            builder: (_) => WheelPage(gateway: gateway),
            settings: settings,
          );
        }
        return AppRouter.onGenerateRoute(settings);
      },
    ),
  );
}

Widget _pageApp(
  AuthSessionController auth,
  _PageWheelGateway gateway, {
  required Locale locale,
  bool reducedMotion = false,
}) {
  return AuthScope(
    controller: auth,
    child: MaterialApp(
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: child!,
      ),
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _delegates,
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: WheelPage(gateway: gateway),
    ),
  );
}

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class _PageWheelGateway implements WheelGateway {
  _PageWheelGateway({List<String> initialOptions = const []}) {
    for (final text in initialOptions) {
      options.add(WheelOptionDto(id: nextId++, text: text, isActive: true));
    }
    sessionExists = initialOptions.isNotEmpty;
  }

  bool sessionExists = false;
  int createCalls = 0;
  int removeCalls = 0;
  int spinCalls = 0;
  int nextId = 100;
  Completer<WheelSpinResultDto>? spinCompleter;
  ApiException? spinError;
  ApiException? removeError;
  final List<WheelOptionDto> options = [];

  @override
  Future<WheelSessionDto> createSession({String? name}) async {
    createCalls++;
    sessionExists = true;
    return _session();
  }

  @override
  Future<WheelSessionDto> getCurrentSession() async {
    if (!sessionExists) {
      throw const ApiException('Not found', statusCode: 404);
    }
    return _session();
  }

  @override
  Future<WheelSessionDto> getSession(int wheelSessionId) async => _session();

  @override
  Future<WheelOptionDto> addOption(int wheelSessionId, String text) async {
    final option = WheelOptionDto(id: nextId++, text: text, isActive: true);
    options.add(option);
    return option;
  }

  @override
  Future<WheelOptionDto> removeOption(int wheelSessionId, int optionId) async {
    removeCalls++;
    if (removeError case final error?) throw error;
    final index = options.indexWhere((option) => option.id == optionId);
    final removed = WheelOptionDto(
      id: options[index].id,
      text: options[index].text,
      isActive: false,
    );
    options[index] = removed;
    return removed;
  }

  @override
  Future<WheelSpinResultDto> spin(int wheelSessionId) {
    spinCalls++;
    if (spinError case final error?) return Future.error(error);
    return spinCompleter?.future ?? Future.value(resultFor(options[1]));
  }

  WheelSpinResultDto resultFor(WheelOptionDto option) => WheelSpinResultDto(
    id: 500,
    wheelSessionId: 20,
    selectedOption: option,
    createdAtUtc: DateTime.utc(2026, 9, 20),
  );

  WheelSessionDto _session() => WheelSessionDto(
    id: 20,
    name: null,
    options: List.unmodifiable(options),
    createdAtUtc: DateTime.utc(2026, 9, 20),
    updatedAtUtc: null,
  );
}

AuthSessionController _authController() {
  final gateway = _WheelAuthGateway();
  return AuthSessionController(
    authGateway: gateway,
    phoneOtpGateway: gateway,
    sessionStore: _WheelSessionStore(),
    now: () => DateTime.utc(2026, 9, 20, 12),
  );
}

class _WheelAuthGateway implements AuthGateway, PhoneOtpGateway {
  AuthResponse get _response => AuthResponse(
    isNewUser: false,
    user: const AuthUser(
      id: 1,
      name: 'User',
      email: 'user@example.com',
      phoneNumber: '+966500000000',
      role: 'User',
    ),
    accessToken: 'jwt',
    refreshToken: 'refresh',
    accessTokenExpiresAtUtc: DateTime.utc(2026, 9, 20, 13),
    refreshTokenExpiresAtUtc: DateTime.utc(2026, 10, 20),
  );

  @override
  Future<AuthResponse> loginWithPhone(String phoneNumber) async => _response;

  @override
  Future<PhoneOtpChallenge> requestPhoneOtp(String phoneNumber) async {
    return PhoneOtpChallenge(
      resendAvailableAtUtc: DateTime.utc(2026, 9, 20, 12, 1),
    );
  }

  @override
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  }) async => _response;

  @override
  Future<AuthResponse> completeRegistration({
    required String phoneNumber,
    required String name,
    required String email,
  }) async => _response;

  @override
  Future<AuthResponse> refresh(String refreshToken) async => _response;

  @override
  Future<void> logout(String refreshToken) async {}
}

class _WheelSessionStore implements AuthSessionStore {
  @override
  Future<void> clear() async {}

  @override
  Future<AuthSession?> read() async => null;

  @override
  Future<void> write(AuthSession session) async {}
}
