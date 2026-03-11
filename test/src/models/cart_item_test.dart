import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/models/cart_item.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('CartItem', () {
    test('should create CartItem with default quantity', () {
      // Arrange
      final product = createMockProduct();

      // Act
      final cartItem = CartItem(product: product);

      // Assert
      expect(cartItem.product, product);
      expect(cartItem.quantity, 1);
    });

    test('should create CartItem with custom quantity', () {
      // Arrange
      final product = createMockProduct();

      // Act
      final cartItem = CartItem(product: product, quantity: 5);

      // Assert
      expect(cartItem.product, product);
      expect(cartItem.quantity, 5);
    });

    test('should allow quantity to be modified', () {
      // Arrange
      final product = createMockProduct();
      final cartItem = CartItem(product: product, quantity: 1);

      // Act
      cartItem.quantity = 3;

      // Assert
      expect(cartItem.quantity, 3);
    });

    test('should maintain product reference after quantity change', () {
      // Arrange
      final product = createMockProduct(id: 123, title: 'Specific Product');
      final cartItem = CartItem(product: product);

      // Act
      cartItem.quantity = 10;

      // Assert
      expect(cartItem.product.id, 123);
      expect(cartItem.product.title, 'Specific Product');
    });
  });
}
