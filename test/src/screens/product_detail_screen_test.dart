import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/screens/product_detail_screen.dart';
import 'package:my_store/src/bloc/cart_bloc.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late CartBloc testCartBloc;

  setUp(() {
    testCartBloc = CartBloc();
  });

  tearDown(() {
    testCartBloc.dispose();
  });

  Widget makeTestableWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  group('ProductDetailScreen Widget Tests', () {
    testWidgets('should display product information', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(
          title: 'Test Product',
          price: 99.99,
          description: 'Test Description',
          category: 'Test Category',
        );

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert - El título aparece en el AppBar y posiblemente en el contenido
        expect(find.text('Test Product'), findsAtLeastNWidgets(1));
        expect(find.text('\$99.99'), findsOneWidget);
        expect(find.text('Test Description'), findsOneWidget);
        expect(find.text('Category: Test Category'), findsOneWidget);
      });
    });

    testWidgets('should display rating information', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(
          ratingRate: 4.5,
          ratingCount: 120,
        );

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert
        expect(find.textContaining('Rating: 4.5'), findsOneWidget);
        expect(find.textContaining('120 reviews'), findsOneWidget);
      });
    });

    testWidgets('should display product image', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(
          image: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ_h68EDwptnQFbogc08LRVc-gN4wYLstrVXw&s',
        );

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Image && 
                       widget.image is NetworkImage &&
                       (widget.image as NetworkImage).url == 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ_h68EDwptnQFbogc08LRVc-gN4wYLstrVXw&s',
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('should have "Add to Cart" button', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct();

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert
        expect(find.widgetWithText(ElevatedButton, 'Add to Cart'), findsOneWidget);
      });
    });

    testWidgets('should show snackbar when adding product to cart', 
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct();

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );
        
        await tester.tap(find.widgetWithText(ElevatedButton, 'Add to Cart'));
        await tester.pump(); // Start the animation
        await tester.pump(const Duration(milliseconds: 100)); // Animation in progress

        // Assert
        expect(find.text('Product added to cart'), findsOneWidget);
      });
    });

    testWidgets('should have AppBar with product title', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct(title: 'Product Title');

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Product Title'), findsOneWidget);
      });
    });

    testWidgets('should be scrollable', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        // Arrange
        final product = createMockProduct();

        // Act
        await tester.pumpWidget(
          makeTestableWidget(ProductDetailScreen(product: product)),
        );

        // Assert
        expect(find.byType(SingleChildScrollView), findsOneWidget);
      });
    });
  });
}
