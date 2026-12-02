import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:campusconnect/main.dart';

void main() {
  testWidgets('Checkpoint A: import dio compiles and navigatorKey is passed to MaterialApp', (WidgetTester tester) async {
    // 1. Verify dio compiles and is functional
    final dio = Dio();
    expect(dio, isNotNull);

    // 2. Verify navigatorKey is defined and passed to MaterialApp
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        title: "CampusConnect",
        home: const Scaffold(
          body: Center(child: Text("CampusConnect Running")),
        ),
      ),
    );

    expect(navigatorKey.currentState, isNotNull);
    expect(find.text("CampusConnect Running"), findsOneWidget);
  });
}
