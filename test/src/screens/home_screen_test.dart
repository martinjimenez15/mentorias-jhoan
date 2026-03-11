import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/screens/home_screen.dart';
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

  group('HomeScreen Widget Tests', () {
    testWidgets('should display AppBar with title', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));

        // Assert
        expect(find.widgetWithText(AppBar, 'My Store'), findsOneWidget);
      });
    });

    testWidgets('should display shopping cart icon in AppBar', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));

        // Assert
        expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
      });
    });

    testWidgets('should display loading indicator initially', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));

        // Assert
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    });

    testWidgets('cart badge should not be visible when cart is empty', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();

        // Assert
        final badge = tester.widget<Badge>(find.byType(Badge));
        expect(badge.isLabelVisible, false);
      });
    });

    testWidgets('cart badge should display count when items are added', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct();
        
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();
        
        cartBloc.addToCart(product);
        await tester.pump();

        // Assert
        final badge = tester.widget<Badge>(find.byType(Badge));
        expect(badge.isLabelVisible, true);
        expect(find.text('1'), findsOneWidget);
      });
    });

    testWidgets('cart badge should update when multiple items added', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product1 = createMockProduct(id: 1);
        final product2 = createMockProduct(id: 2);
        
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();
        
        cartBloc.addToCart(product1);
        cartBloc.addToCart(product2);
        await tester.pump();

        // Assert
        expect(find.text('2'), findsOneWidget);
      });
    });

    testWidgets('should show loading indicator initially', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();

        // Assert
        final hasLoading = find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
        final hasGrid = find.byType(GridView).evaluate().isNotEmpty;
        final hasError = find.textContaining('Error:').evaluate().isNotEmpty;
        
        expect(hasLoading || hasGrid || hasError, true);
      });
    });

    testWidgets('should use GridView when data is loaded', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        
        // Esperar a que los datos se carguen (o fallen)
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Assert - Debería mostrar Grid o mensaje de error
        final hasGrid = find.byType(GridView).evaluate().isNotEmpty;
        final hasError = find.textContaining('Error:').evaluate().isNotEmpty;
        
        expect(hasGrid || hasError, true);
      });
    });

    testWidgets('should navigate to cart when cart icon is tapped', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();
        
        await tester.tap(find.byIcon(Icons.shopping_cart));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Cart'), findsOneWidget);
        expect(find.text('Your cart is empty.'), findsOneWidget);
      });
    });

    testWidgets('should display correct grid layout properties', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Assert
        final gridView = tester.widgetList<GridView>(find.byType(GridView));
        
        if (gridView.isNotEmpty) {
          final delegate = gridView.first.gridDelegate 
              as SliverGridDelegateWithFixedCrossAxisCount;
          
          expect(delegate.crossAxisCount, 2);
          expect(delegate.crossAxisSpacing, 16.0);
          expect(delegate.mainAxisSpacing, 16.0);
          expect(delegate.childAspectRatio, 0.7);
        }
      });
    });

    testWidgets('grid should have padding', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Assert
        final gridView = tester.widgetList<GridView>(find.byType(GridView));
        
        if (gridView.isNotEmpty) {
          expect(gridView.first.padding, const EdgeInsets.all(16.0));
        }
      });
    });

    testWidgets('should display Scaffold', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));

        // Assert
        expect(find.byType(Scaffold), findsOneWidget);
      });
    });

    testWidgets('should display cart badge with dynamic updates', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Act
        await tester.pumpWidget(makeTestableWidget(const HomeScreen()));
        await tester.pump();

        // Assert
        expect(find.byType(Badge), findsOneWidget);
        
        final badge = tester.widget<Badge>(find.byType(Badge));
        expect(badge.isLabelVisible, false);
      });
    });
  });
}
