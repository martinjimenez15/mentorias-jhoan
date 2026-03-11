import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/screens/cart_screen.dart';
import 'package:my_store/src/bloc/cart_bloc.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUp(() {
    cartBloc.clearCart();
  });

  tearDown(() {
    cartBloc.clearCart();
  });

  Widget makeTestableWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  group('CartScreen Widget Tests', () {
    testWidgets('should display empty cart message when cart is empty', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));

        // Assert
        expect(find.text('Your cart is empty.'), findsOneWidget);
      });
    });

    testWidgets('should display cart items when cart has products', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(
          title: 'Test Product',
          price: 99.99,
        );
        cartBloc.addToCart(product);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();

        // Assert
        expect(find.text('Test Product'), findsOneWidget);
        expect(find.textContaining('Quantity: 1'), findsOneWidget);
      });
    });

    testWidgets('should display correct quantity for items', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(title: 'Test Product');
        cartBloc.addToCart(product);
        cartBloc.addToCart(product);
        cartBloc.addToCart(product);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();

        // Assert
        expect(find.textContaining('Quantity: 3'), findsOneWidget);
      });
    });

    testWidgets('should calculate and display item subtotal correctly', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(price: 50.0);
        cartBloc.addToCart(product);
        cartBloc.addToCart(product);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();

        // Assert
        expect(find.textContaining('\$100.00'), findsAtLeastNWidgets(1));
      });
    });

    testWidgets('should display total price', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product1 = createMockProduct(id: 1, price: 50.0);
        final product2 = createMockProduct(id: 2, price: 30.0);
        cartBloc.addToCart(product1);
        cartBloc.addToCart(product2);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Total:'), findsOneWidget);
        expect(find.textContaining('\$80.00'), findsOneWidget);
      });
    });

    testWidgets('should have clear cart button in AppBar', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));

        // Assert
        expect(find.byIcon(Icons.clear), findsOneWidget);
      });
    });

    testWidgets('should clear cart when clear button is tapped', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct();
        cartBloc.addToCart(product);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump(); // Dar tiempo al stream para emitir
        await tester.pumpAndSettle();
        
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Your cart is empty.'), findsOneWidget);
      });
    });

    testWidgets('should have remove button for each item', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product1 = createMockProduct(id: 1, title: 'Product 1');
        final product2 = createMockProduct(id: 2, title: 'Product 2');
        cartBloc.addToCart(product1);
        cartBloc.addToCart(product2);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();

        // Assert
        expect(find.byIcon(Icons.remove_shopping_cart), findsNWidgets(2));
      });
    });

    testWidgets('should remove item when remove button is tapped', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product1 = createMockProduct(id: 1, title: 'Product 1');
        final product2 = createMockProduct(id: 2, title: 'Product 2');
        cartBloc.addToCart(product1);
        cartBloc.addToCart(product2);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();
        
        await tester.tap(find.byIcon(Icons.remove_shopping_cart).first);
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Product 1'), findsNothing);
        expect(find.text('Product 2'), findsOneWidget);
      });
    });

    testWidgets('should display product images', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(
          image: 'https://example.com/image.jpg',
        );
        cartBloc.addToCart(product);

        // Act
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        await tester.pump();
        await tester.pumpAndSettle();

        // Assert
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Image && 
                       widget.image is NetworkImage,
          ),
          findsAtLeastNWidgets(1),
        );
      });
    });

    testWidgets('should update UI when cart changes', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        await tester.pumpWidget(makeTestableWidget(const CartScreen()));
        expect(find.text('Your cart is empty.'), findsOneWidget);

        // Act
        final product = createMockProduct(title: 'New Product');
        cartBloc.addToCart(product);
        await tester.pump();

        // Assert
        expect(find.text('Your cart is empty.'), findsNothing);
        expect(find.text('New Product'), findsOneWidget);
      });
    });
  });
}
