import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/models/product.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('Rating', () {
    test('should create Rating from constructor', () {
      // Arrange & Act
      final rating = Rating(rate: 4.5, count: 100);

      // Assert
      expect(rating.rate, 4.5);
      expect(rating.count, 100);
    });

    test('should create Rating from JSON', () {
      // Arrange
      final json = {'rate': 4.5, 'count': 100};

      // Act
      final rating = Rating.fromJson(json);

      // Assert
      expect(rating.rate, 4.5);
      expect(rating.count, 100);
    });

    test('should handle integer rate values in JSON', () {
      // Arrange
      final json = {'rate': 4, 'count': 100};

      // Act
      final rating = Rating.fromJson(json);

      // Assert
      expect(rating.rate, 4.0);
      expect(rating.count, 100);
    });
  });

  group('Product', () {
    test('should create Product from constructor', () {
      // Arrange
      final rating = Rating(rate: 4.5, count: 100);

      // Act
      final product = Product(
        id: 1,
        title: 'Test Product',
        price: 99.99,
        description: 'Test Description',
        category: 'Test Category',
        image: 'https://example.com/image.jpg',
        rating: rating,
      );

      // Assert
      expect(product.id, 1);
      expect(product.title, 'Test Product');
      expect(product.price, 99.99);
      expect(product.description, 'Test Description');
      expect(product.category, 'Test Category');
      expect(product.image, 'https://example.com/image.jpg');
      expect(product.rating, rating);
    });

    test('should create Product from JSON', () {
      // Arrange
      final jsonMap = jsonDecode(mockProductJson);

      // Act
      final product = Product.fromJson(jsonMap);

      // Assert
      expect(product.id, 1);
      expect(product.title, "Fjallraven - Foldsack No. 1 Backpack, Fits 15 Laptops");
      expect(product.price, 109.95);
      expect(product.description, "Your perfect pack for everyday use and walks in the forest.");
      expect(product.category, "men's clothing");
      expect(product.image, "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg");
      expect(product.rating.rate, 3.9);
      expect(product.rating.count, 120);
    });

    test('should handle integer price values in JSON', () {
      // Arrange
      final json = {
        'id': 1,
        'title': 'Test',
        'price': 100,
        'description': 'Desc',
        'category': 'Cat',
        'image': 'img.jpg',
        'rating': {'rate': 4.0, 'count': 10}
      };

      // Act
      final product = Product.fromJson(json);

      // Assert
      expect(product.price, 100.0);
    });

    test('should create multiple products from JSON list', () {
      // Arrange
      final jsonList = jsonDecode(mockProductsListJson) as List;

      // Act
      final products = jsonList.map((json) => Product.fromJson(json)).toList();

      // Assert
      expect(products.length, 2);
      expect(products[0].id, 1);
      expect(products[0].title, 'Product 1');
      expect(products[1].id, 2);
      expect(products[1].title, 'Product 2');
    });
  });
}
