import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/services/cart_service.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late CartService cartService;

  setUp(() {
    cartService = CartService();
  });

  group('CartService', () {
    test('should start with empty cart', () {
      // Assert
      expect(cartService.items, isEmpty);
      expect(cartService.totalPrice, 0.0);
    });

    test('should add product to cart', () {
      // Arrange
      final product = createMockProduct(id: 1, price: 100.0);

      // Act
      cartService.addToCart(product);

      // Assert
      expect(cartService.items.length, 1);
      expect(cartService.items[0].product.id, 1);
      expect(cartService.items[0].quantity, 1);
    });

    test('should increment quantity when adding same product twice', () {
      // Arrange
      final product = createMockProduct(id: 1);

      // Act
      cartService.addToCart(product);
      cartService.addToCart(product);

      // Assert
      expect(cartService.items.length, 1);
      expect(cartService.items[0].quantity, 2);
    });

    test('should add different products separately', () {
      // Arrange
      final product1 = createMockProduct(id: 1);
      final product2 = createMockProduct(id: 2);

      // Act
      cartService.addToCart(product1);
      cartService.addToCart(product2);

      // Assert
      expect(cartService.items.length, 2);
      expect(cartService.items[0].product.id, 1);
      expect(cartService.items[1].product.id, 2);
    });

    test('should remove item from cart', () {
      // Arrange
      final product = createMockProduct();
      cartService.addToCart(product);
      final cartItem = cartService.items[0];

      // Act
      cartService.removeFromCart(cartItem);

      // Assert
      expect(cartService.items, isEmpty);
    });

    test('should clear all items from cart', () {
      // Arrange
      final product1 = createMockProduct(id: 1);
      final product2 = createMockProduct(id: 2);
      cartService.addToCart(product1);
      cartService.addToCart(product2);

      // Act
      cartService.clearCart();

      // Assert
      expect(cartService.items, isEmpty);
      expect(cartService.totalPrice, 0.0);
    });

    test('should calculate total price correctly', () {
      // Arrange
      final product1 = createMockProduct(id: 1, price: 50.0);
      final product2 = createMockProduct(id: 2, price: 30.0);

      // Act
      cartService.addToCart(product1);
      cartService.addToCart(product1); // quantity = 2
      cartService.addToCart(product2); // quantity = 1

      // Assert
      // (50.0 * 2) + (30.0 * 1) = 130.0
      expect(cartService.totalPrice, 130.0);
    });

    test('should calculate total price with zero items', () {
      // Assert
      expect(cartService.totalPrice, 0.0);
    });

    test('should update total price after removing item', () {
      // Arrange
      final product1 = createMockProduct(id: 1, price: 50.0);
      final product2 = createMockProduct(id: 2, price: 30.0);
      cartService.addToCart(product1);
      cartService.addToCart(product2);
      
      // Act
      cartService.removeFromCart(cartService.items[0]);

      // Assert
      expect(cartService.totalPrice, 30.0);
    });

    test('should handle multiple quantities in price calculation', () {
      // Arrange
      final product = createMockProduct(price: 25.5);

      // Act
      cartService.addToCart(product);
      cartService.addToCart(product);
      cartService.addToCart(product);

      // Assert
      expect(cartService.items[0].quantity, 3);
      expect(cartService.totalPrice, 76.5);
    });
  });
}
