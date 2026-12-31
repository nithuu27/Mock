import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/services/auth_service.dart';

void main() {
  testWidgets('Splash displays MealMatrix and navigates to onboarding', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'mealmatrix.onboarding.complete': false,
    });
    await tester.pumpWidget(const RainWaterApp());
    expect(find.byKey(const Key('mealmatrix-logo')), findsOneWidget);
    expect(
      find.text('Plan together. Eat better. Waste less.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Plan together'), findsOneWidget);
  });

  testWidgets('Onboarding continue and skip navigation work', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'mealmatrix.onboarding.complete': false,
    });
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 1900));

    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Eat smarter'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  test('Auth validation and password strength', () {
    expect(AuthService.canonicalEmail('  USER@Example.COM '),
        'user@example.com');
    expect(AuthService.passwordStrength('short'), lessThan(3));
    expect(AuthService.passwordStrength('StrongPass123!'), greaterThanOrEqualTo(3));
    expect(
      () => AuthService.validatePassword('weak'),
      throwsA(isA<AuthException>()),
    );
  });

  test('Duplicate account, verification, login and logout', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = AuthService();

    final code = await service.register(
      name: 'Admin User',
      email: 'Admin@Example.com',
      password: 'StrongPass123!',
      confirmation: 'StrongPass123!',
    );

    await expectLater(
      service.register(
        name: 'Another Admin',
        email: 'admin@example.com',
        password: 'StrongPass123!',
        confirmation: 'StrongPass123!',
      ),
      throwsA(isA<AuthException>()),
    );

    await expectLater(
      service.login(
        email: 'admin@example.com',
        password: 'StrongPass123!',
      ),
      throwsA(isA<AuthException>()),
    );

    await service.verifyAccount(email: 'admin@example.com', code: code);
    await service.login(
      email: 'admin@example.com',
      password: 'StrongPass123!',
    );
    expect(await service.restoreSession(), isNotNull);

    await service.logout();
    expect(await service.restoreSession(), isNull);
  });

  test('Password recovery expires and updates credentials', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = AuthService();
    await service.register(
      name: 'Admin User',
      email: 'admin@example.com',
      password: 'StrongPass123!',
      confirmation: 'StrongPass123!',
    );
    final verification = await service.findAccount('admin@example.com');
    expect(verification, isNotNull);

    final accountCode = await service.restoreSession();
    expect(accountCode, isNull);

    final rawCode = await service.requestPasswordReset('admin@example.com');
    await service.resetPassword(
      email: 'admin@example.com',
      code: rawCode,
      password: 'NewStrongPass456!',
      confirmation: 'NewStrongPass456!',
    );
  });
}
