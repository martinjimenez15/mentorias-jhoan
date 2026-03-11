import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_store/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:my_store/src/bloc/cart_bloc.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    tearDown(() {
      cartBloc.clearCart();
    });

    testWidgets('Complete user flow: Login -> Browse -> Add to cart -> View cart',
        (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));

      // Act
      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'mor_2314',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        '83r5^_',
      );
      
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Assert
      expect(find.text('My Store'), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Assert
      final gridView = find.byType(GridView);
      if (gridView.evaluate().isNotEmpty) {
        // Act
        final addToCartButtons = find.byIcon(Icons.add_shopping_cart);
        if (addToCartButtons.evaluate().isNotEmpty) {
          await tester.tap(addToCartButtons.first);
          await tester.pumpAndSettle();

          // Assert
          expect(find.text('Product added to cart'), findsOneWidget);
          await tester.pumpAndSettle(const Duration(seconds: 2));

          // Assert
          expect(find.text('1'), findsOneWidget);

          // Act
          await tester.tap(addToCartButtons.at(1));
          await tester.pumpAndSettle();

          // Assert
          expect(find.text('2'), findsOneWidget);
          await tester.pumpAndSettle(const Duration(seconds: 2));

          // Act
          await tester.tap(find.byIcon(Icons.shopping_cart));
          await tester.pumpAndSettle();

          // Assert
          expect(find.text('Cart'), findsOneWidget);
          expect(find.text('Total:'), findsOneWidget);
          
          expect(find.byType(ListTile), findsNWidgets(2));
          
          expect(find.byIcon(Icons.remove_shopping_cart), findsNWidgets(2));

          await tester.tap(find.byIcon(Icons.remove_shopping_cart).first);
          await tester.pumpAndSettle();

          // Assert
          expect(find.byType(ListTile), findsOneWidget);

          // Act
          await tester.tap(find.byIcon(Icons.clear));
          await tester.pumpAndSettle();

          // Assert
          expect(find.text('Your cart is empty.'), findsOneWidget);
        }
      }
    });

    testWidgets('Product detail flow: Browse -> View detail -> Add to cart',
        (WidgetTester tester) async {
      // Arrange - Start the app
      app.main();
      await tester.pumpAndSettle();

      // Act - Login
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Wait for products to load
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Act - Tap on first product card (not the add button, the card itself)
      final cards = find.byType(Card);
      if (cards.evaluate().isNotEmpty) {
        final gestureDetectors = find.byType(GestureDetector);
        if (gestureDetectors.evaluate().isNotEmpty) {
          // Find the first GestureDetector that's not inside an IconButton
          await tester.tap(cards.first);
          await tester.pumpAndSettle();

          // Assert - Should navigate to product detail screen
          expect(find.text('Add to Cart'), findsOneWidget);
          expect(find.byType(SingleChildScrollView), findsOneWidget);

          // Act - Add to cart from detail screen
          await tester.tap(find.widgetWithText(ElevatedButton, 'Add to Cart'));
          await tester.pumpAndSettle();

          // Assert - Snackbar should appear
          expect(find.text('Product added to cart'), findsOneWidget);

          // Act - Go back
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          // Assert - Should be back at home screen with item in cart
          expect(find.text('My Store'), findsOneWidget);
          expect(find.text('1'), findsOneWidget);
        }
      }
    });

    testWidgets('Cart persistence: Add items and check cart badge',
        (WidgetTester tester) async {
      // Arrange - Start the app
      app.main();
      await tester.pumpAndSettle();

      // Act - Login
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Wait for products
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Act - Add multiple items
      final addButtons = find.byIcon(Icons.add_shopping_cart);
      if (addButtons.evaluate().length >= 3) {
        await tester.tap(addButtons.at(0));
        await tester.pumpAndSettle(const Duration(seconds: 1));
        
        await tester.tap(addButtons.at(0)); // Same product twice
        await tester.pumpAndSettle(const Duration(seconds: 1));
        
        await tester.tap(addButtons.at(1)); // Different product
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Assert - Badge should show 2 (2 different products)
        expect(find.text('2'), findsOneWidget);

        // Act - Open cart
        await tester.tap(find.byIcon(Icons.shopping_cart));
        await tester.pumpAndSettle();

        // Assert - First item should have quantity 2
        expect(find.textContaining('Quantity: 2'), findsOneWidget);
        expect(find.textContaining('Quantity: 1'), findsOneWidget);
      }
    });

    testWidgets('Empty cart flow', (WidgetTester tester) async {
      // Arrange - Start the app
      app.main();
      await tester.pumpAndSettle();

      // Act - Login
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Act - Go directly to cart
      await tester.tap(find.byIcon(Icons.shopping_cart));
      await tester.pumpAndSettle();

      // Assert - Should show empty message
      expect(find.text('Your cart is empty.'), findsOneWidget);

      // Assert - Should not show total
      expect(find.text('Total:'), findsNothing);

      // Act - Go back to home
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Assert - Should be at home
      expect(find.text('My Store'), findsOneWidget);
    });
  });
}
