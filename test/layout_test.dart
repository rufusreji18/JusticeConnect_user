import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justiceconnect/screens/auth/login_screen.dart';
import 'package:justiceconnect/screens/auth/register_screen.dart';

void main() {
  testWidgets('Test login layout', (WidgetTester tester) async {
    FlutterError.onError = (FlutterErrorDetails details) {
      print('FLUTTER_ERROR: ${details.exception}');
    };
    await tester.pumpWidget(MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('Test register layout', (WidgetTester tester) async {
    FlutterError.onError = (FlutterErrorDetails details) {
      print('FLUTTER_ERROR: ${details.exception}');
    };
    await tester.pumpWidget(MaterialApp(home: RegisterScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
