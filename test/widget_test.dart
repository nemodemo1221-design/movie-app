import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/cubits/app_cubits.dart';

void main() {
  testWidgets(
      'Login screen renders, validates, and navigates to Register and Forget Password',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AppCubits.initialize(
        child: MaterialApp(
          initialRoute: RoutesManager.login,
          routes: RoutesManager.routes,
          onGenerateRoute: RoutesManager.onGenerateRoute,
        ),
      ),
    );

    // Login screen UI check
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Login With Google'), findsOneWidget);
    expect(find.text('Forget Password ?'), findsOneWidget);
    expect(find.text('Create One'), findsOneWidget);

    // Trigger empty form validation
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Navigate to Forget Password
    await tester.ensureVisible(find.text('Forget Password ?'));
    await tester.tap(find.text('Forget Password ?'));
    await tester.pumpAndSettle();
    expect(find.text('Forget Password'), findsOneWidget);
    expect(find.text('Verify Email'), findsOneWidget);

    // Validate Forget Password email
    await tester.tap(find.text('Verify Email'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);

    // Navigate back to Login
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Navigate to Register screen
    await tester.ensureVisible(find.text('Create One'));
    await tester.tap(find.text('Create One'));
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // Trigger Register form validation
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
  });
}
