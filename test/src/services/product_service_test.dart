import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/services/product_service.dart';
import 'package:my_store/src/models/product.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late ProductService productService;

  setUp(() {
    productService = ProductService();
  });

  group('ProductService', () {
    // Nota: Estos tests llaman a la API real porque el servicio no tiene
    // inyección de dependencias. En un proyecto real, deberías inyectar
    // el cliente HTTP para poder mockearlo.

    test('should return list of products from API', () async {
      // Act
      final result = await productService.getProducts();

      // Assert
      expect(result, isA<List<Product>>());
      expect(result.isNotEmpty, true);
      
      // Verificar estructura del primer producto
      final firstProduct = result.first;
      expect(firstProduct.id, isA<int>());
      expect(firstProduct.title, isA<String>());
      expect(firstProduct.price, isA<double>());
      expect(firstProduct.description, isA<String>());
      expect(firstProduct.category, isA<String>());
      expect(firstProduct.image, isA<String>());
      expect(firstProduct.rating, isNotNull);
      expect(firstProduct.rating.rate, isA<double>());
      expect(firstProduct.rating.count, isA<int>());
    }, skip: false); // Cambiar a true si no tienes conexión a Internet

    test('should parse JSON correctly', () {
      // Arrange
      final jsonList = jsonDecode(mockProductsListJson) as List;

      // Act
      final products = jsonList.map((json) => Product.fromJson(json)).toList();

      // Assert
      expect(products.length, 2);
      expect(products[0].id, 1);
      expect(products[0].title, 'Product 1');
      expect(products[0].price, 100.0);
      expect(products[1].id, 2);
      expect(products[1].title, 'Product 2');
      expect(products[1].price, 200.0);
    });

    test('should handle empty JSON array', () {
      // Arrange
      final jsonList = jsonDecode('[]') as List;

      // Act
      final products = jsonList.map((json) => Product.fromJson(json)).toList();

      // Assert
      expect(products, isEmpty);
    });

    test('should create Product from JSON correctly', () {
      // Arrange
      final jsonMap = jsonDecode(mockProductJson);

      // Act
      final product = Product.fromJson(jsonMap);

      // Assert
      expect(product.id, 1);
      expect(product.title, "Fjallraven - Foldsack No. 1 Backpack, Fits 15 Laptops");
      expect(product.price, 109.95);
      expect(product.rating.rate, 3.9);
      expect(product.rating.count, 120);
    });
  });
}
