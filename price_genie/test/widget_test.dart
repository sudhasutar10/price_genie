import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:price_genie/screens/login_page.dart';

void main() {
  testWidgets('Login screen loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Price Genie'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.textContaining('Login'), findsOneWidget);
  });
}