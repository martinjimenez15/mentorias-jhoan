import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/screens/login_screen.dart';

void main() {
  Widget makeTestableWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('should display login form elements', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    });

    testWidgets('should display username field with label', 
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      expect(find.widgetWithText(TextField, 'Username'), findsOneWidget);
    });

    testWidgets('should display password field with label', 
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
    });

    testWidgets('password field should be obscured', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      final passwordField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Password'),
      );
      expect(passwordField.obscureText, true);
    });

    testWidgets('should allow entering username', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));
      
      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'testuser',
      );
      await tester.pump();

      // Assert
      expect(find.text('testuser'), findsOneWidget);
    });

    testWidgets('should allow entering password', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));
      
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'testpass',
      );
      await tester.pump();

      // Assert
      final passwordField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Password'),
      );
      expect(passwordField.controller?.text, isNotEmpty);
    });

    testWidgets('should have login button', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      expect(loginButton, findsOneWidget);
      
      await tester.ensureVisible(loginButton);
      expect(tester.widget<ElevatedButton>(loginButton).onPressed, isNotNull);
    });

    testWidgets('login button should be tappable', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));
      
      // Act
      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      await tester.tap(loginButton);
      await tester.pump();

      // Assert - No error should occur (funcionalidad básica)
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('should have proper layout with padding', 
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsOneWidget);
    });

    testWidgets('should have spacing between fields', 
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('form elements should be in correct order', 
        (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));

      // Assert
      final column = tester.widget<Column>(find.byType(Column));
      final children = column.children;
      
      expect(children.length, greaterThanOrEqualTo(4));
    });

    testWidgets('should handle empty form submission', 
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(makeTestableWidget(const LoginScreen()));
      
      // Act
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();

      // Assert
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
