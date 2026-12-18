import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:padel_equipment_rental_and_management_system/screens/auth/login_screen.dart';

void main() {
  testWidgets('login screen renders auth fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}
