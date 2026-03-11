import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/bloc/cart_bloc.dart';
import 'package:my_store/src/models/cart_item.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late CartBloc testCartBloc;

  setUp(() {
    testCartBloc = CartBloc();
  });

  tearDown(() {
    testCartBloc.dispose();
  });

  group('CartBloc', () {
    test('should start with empty cart', () {
      // Assert
      expect(testCartBloc.currentCartItems, isEmpty);
    });

    test('should add product to cart', () {
      // Arrange
      final product = createMockProduct(id: 1, price: 100.0);
      
      // Act
      testCartBloc.addToCart(product);
      
      // Assert
      expect(testCartBloc.currentCartItems.length, 1);
      expect(testCartBloc.currentCartItems[0].product.id, 1);
      expect(testCartBloc.currentCartItems[0].quantity, 1);
    });

    test('should increment quantity when adding same product twice', () {
      // Arrange
      final product = createMockProduct(id: 1);
      
      // Act
      testCartBloc.addToCart(product);
      testCartBloc.addToCart(product);
      
      // Assert
      expect(testCartBloc.currentCartItems.length, 1);
      expect(testCartBloc.currentCartItems[0].quantity, 2);
    });

    test('should add different products separately', () {
      // Arrange
      final product1 = createMockProduct(id: 1);
      final product2 = createMockProduct(id: 2);
      
      // Act
      testCartBloc.addToCart(product1);
      testCartBloc.addToCart(product2);
      
      // Assert
      expect(testCartBloc.currentCartItems.length, 2);
      expect(testCartBloc.currentCartItems[0].product.id, 1);
      expect(testCartBloc.currentCartItems[1].product.id, 2);
    });

    test('should emit events to stream when adding products', () async {
      // Arrange
      final product = createMockProduct(id: 1);
      final List<List<CartItem>> emittedValues = [];
      
      final subscription = testCartBloc.cartStream.listen((items) {
        emittedValues.add(List.from(items));
      });
      
      // Act
      testCartBloc.addToCart(product);
      await Future.delayed(Duration(milliseconds: 100));
      
      // Assert
      expect(emittedValues.length, 1);
      expect(emittedValues[0].length, 1);
      expect(emittedValues[0][0].product.id, 1);
      
      await subscription.cancel();
    });

    test('should remove item from cart', () async {
      // Arrange
      final product = createMockProduct();
      testCartBloc.addToCart(product);
      final cartItem = testCartBloc.currentCartItems[0];
      
      // Act
      testCartBloc.removeFromCart(cartItem);
      
      //Assert
      expect(testCartBloc.currentCartItems, isEmpty);
    });

    test('should clear all items from cart', () {
      // Arrange
      final product1 = createMockProduct(id: 1);
      final product2 = createMockProduct(id: 2);
      testCartBloc.addToCart(product1);
      testCartBloc.addToCart(product2);
      
      // Act
      testCartBloc.clearCart();
      
      // Assert
      expect(testCartBloc.currentCartItems, isEmpty);
    });

    test('should emit events when clearing cart', () async {
      // Arrange
      final product = createMockProduct();
      testCartBloc.addToCart(product);
      
      final List<List<CartItem>> emittedValues = [];
      final subscription = testCartBloc.cartStream.listen((items) {
        emittedValues.add(List.from(items));
      });
      
      // Act
      testCartBloc.clearCart();
      await Future.delayed(Duration(milliseconds: 100));
      
      // Assert
      expect(emittedValues.isNotEmpty, true);
      expect(emittedValues.last, isEmpty);
      
      await subscription.cancel();
    });

    test('should maintain cart state across multiple operations', () {
      // Arrange
      final product1 = createMockProduct(id: 1, price: 50.0);
      final product2 = createMockProduct(id: 2, price: 30.0);
      
      // Act
      testCartBloc.addToCart(product1);
      testCartBloc.addToCart(product1); // Incrementar quantity
      testCartBloc.addToCart(product2);
      
      // Assert
      final currentItems = testCartBloc.currentCartItems;
      expect(currentItems.length, 2);
      expect(currentItems[0].quantity, 2);
      expect(currentItems[1].quantity, 1);
    });

    test('currentCartItems should reflect actual cart state', () {
      // Arrange
      final product1 = createMockProduct(id: 1);
      final product2 = createMockProduct(id: 2);
      
      // Act & Assert
      expect(testCartBloc.currentCartItems.length, 0);
      
      testCartBloc.addToCart(product1);
      expect(testCartBloc.currentCartItems.length, 1);
      
      testCartBloc.addToCart(product2);
      expect(testCartBloc.currentCartItems.length, 2);
      
      testCartBloc.clearCart();
      expect(testCartBloc.currentCartItems.length, 0);
    });
  });
}
