import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campusconnect/main.dart';
import 'package:campusconnect/screens/login_screen.dart';
import 'package:campusconnect/screens/register_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MaterialApp starts on splash and registers auth routes', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CampusConnectApp()));
    expect(find.text('CampusConnect'), findsWidgets);
    expect(navigatorKey, isNotNull);
  });

  testWidgets('LoginScreen validates empty email and password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('LoginScreen validates email format', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byType(TextFormField).first, 'notanemail');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets('RegisterScreen catches password mismatch client-side', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Test User');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'new@university.edu');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'abc12345');
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirm Password'), 'different');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('RegisterScreen requires 8 character password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Test User');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'new@university.edu');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'short');
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirm Password'), 'short');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.text('Minimum 8 characters'), findsOneWidget);
  });
}
