import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:padel_equipment_rental_and_management_system/screens/auth/login_screen.dart';
import 'package:padel_equipment_rental_and_management_system/utils/auth_validators.dart';

void main() {
  group('auth validators', () {
    test('accepts valid name and email', () {
      expect(AuthValidators.name('Hassan Ali'), isNull);
      expect(AuthValidators.email('hassan@example.com'), isNull);
    });

    test('rejects invalid name and email', () {
      expect(AuthValidators.name('A1'), isNotNull);
      expect(AuthValidators.email('hassan@invalid'), isNotNull);
    });

    test('enforces signup password strength', () {
      expect(AuthValidators.signupPassword('Pass1234'), isNull);
      expect(AuthValidators.signupPassword('pass1234'), isNotNull);
      expect(AuthValidators.signupPassword('PASSWORD'), isNotNull);
      expect(AuthValidators.signupPassword('12345678'), isNotNull);
    });

    test('checks password confirmation', () {
      expect(AuthValidators.confirmPassword('Pass1234', 'Pass1234'), isNull);
      expect(
        AuthValidators.confirmPassword('Other1234', 'Pass1234'),
        isNotNull,
      );
    });
  });

  testWidgets('login screen renders auth fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}
