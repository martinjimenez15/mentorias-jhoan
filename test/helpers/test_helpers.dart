import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/models/product.dart';
import 'package:my_store/src/models/cart_item.dart';

/// Mock HttpOverrides para las imágenes de red en los tests
class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

class _MockHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _MockHttpClientRequest();
  }

  @override
  bool autoUncompress = true;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 0);

  @override
  int? maxConnectionsPerHost;

  @override
  String? userAgent;

  @override
  Function(String line)? keyLog;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  void addCredentials(
      Uri url, String realm, HttpClientCredentials credentials) {}

  @override
  void addProxyCredentials(
      String host, int port, String realm, HttpClientCredentials credentials) {}

  @override
  set authenticate(
      Future<bool> Function(Uri url, String scheme, String? realm)? f) {}

  @override
  set authenticateProxy(
      Future<bool> Function(
              String host, int port, String scheme, String? realm)?
          f) {}

  @override
  set badCertificateCallback(
      bool Function(X509Certificate cert, String host, int port)? callback) {}

  @override
  void close({bool force = false}) {}

  @override
  set connectionFactory(
      Future<ConnectionTask<Socket>> Function(
              Uri url, String? proxyHost, int? proxyPort)?
          f) {}

  @override
  set findProxy(String Function(Uri url)? f) {}
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async {
    return _MockHttpClientResponse();
  }

  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    // Return empty defaults for common methods
    if (invocation.memberName == #write ||
        invocation.memberName == #writeAll ||
        invocation.memberName == #writeCharCode ||
        invocation.memberName == #writeln ||
        invocation.memberName == #add ||
        invocation.memberName == #addError) {
      return null;
    }
    if (invocation.memberName == #addStream || invocation.memberName == #flush) {
      return Future.value();
    }
    return super.noSuchMethod(invocation);
  }
}

class _MockHttpClientResponse implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => 0;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    // Retornar un PNG simple de 1x1 transparente
    // PNG header + mínimo contenido necesario para ser válido
    final pngBytes = [
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR chunk
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1 image
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89,
      0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, // IDAT chunk
      0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01,
      0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, // IEND chunk
      0xAE, 0x42, 0x60, 0x82,
    ];
    return Stream<List<int>>.value(pngBytes).listen(onData,
        onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    // Return empty/default values for common stream operations
    if (invocation.memberName == #isEmpty || invocation.memberName == #every) {
      return Future.value(true);
    }
    if (invocation.memberName == #length) {
      return Future.value(0);
    }
    if (invocation.memberName == #toList) {
      return Future.value(<List<int>>[]);
    }
    if (invocation.memberName == #toSet) {
      return Future.value(<List<int>>{});
    }
    return super.noSuchMethod(invocation);
  }
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    // Return empty/default values
    if (invocation.isGetter) {
      return null;
    }
    return super.noSuchMethod(invocation);
  }
}

/// Función helper para mockear imágenes de red en los tests
Future<T> mockNetworkImagesFor<T>(Future<T> Function() body) async {
  return await HttpOverrides.runZoned(
    body,
    createHttpClient: (_) => _MockHttpClient(),
  );
}


/// Crea un producto de prueba con valores por defecto
Product createMockProduct({
  int id = 1,
  String title = 'Test Product',
  double price = 99.99,
  String description = 'Test Description',
  String category = 'Test Category',
  String image = 'https://example.com/image.jpg',
  double ratingRate = 4.5,
  int ratingCount = 100,
}) {
  return Product(
    id: id,
    title: title,
    price: price,
    description: description,
    category: category,
    image: image,
    rating: Rating(rate: ratingRate, count: ratingCount),
  );
}

/// Crea un item del carrito de prueba
CartItem createMockCartItem({
  Product? product,
  int quantity = 1,
}) {
  return CartItem(
    product: product ?? createMockProduct(),
    quantity: quantity,
  );
}

/// JSON de ejemplo de un producto de la API
const String mockProductJson = '''
{
  "id": 1,
  "title": "Fjallraven - Foldsack No. 1 Backpack, Fits 15 Laptops",
  "price": 109.95,
  "description": "Your perfect pack for everyday use and walks in the forest.",
  "category": "men's clothing",
  "image": "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg",
  "rating": {
    "rate": 3.9,
    "count": 120
  }
}
''';

/// JSON de ejemplo de una lista de productos
const String mockProductsListJson = '''
[
  {
    "id": 1,
    "title": "Product 1",
    "price": 100.0,
    "description": "Description 1",
    "category": "Category 1",
    "image": "https://example.com/1.jpg",
    "rating": {
      "rate": 4.0,
      "count": 50
    }
  },
  {
    "id": 2,
    "title": "Product 2",
    "price": 200.0,
    "description": "Description 2",
    "category": "Category 2",
    "image": "https://example.com/2.jpg",
    "rating": {
      "rate": 4.5,
      "count": 75
    }
  }
]
''';

/// JSON de respuesta exitosa de login
const String mockLoginSuccessJson = '''
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjEsInVzZXIiOiJqb2huZCIsImlhdCI6MTY5OTg4ODAwMH0.123456"
}
''';
