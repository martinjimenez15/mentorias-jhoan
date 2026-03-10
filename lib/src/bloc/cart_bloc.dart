import 'dart:async';

import 'package:my_store/src/models/cart_item.dart';
import 'package:my_store/src/models/product.dart';
import 'package:my_store/src/services/cart_service.dart';

class CartBloc {
  final _cartService = CartService();

  final _cartController = StreamController<List<CartItem>>.broadcast();
  Stream<List<CartItem>> get cartStream => _cartController.stream;
  List<CartItem> get currentCartItems => _cartService.items;

  void addToCart(Product product) {
    _cartService.addToCart(product);
    _cartController.sink.add(_cartService.items);
  }

  void removeFromCart(CartItem cartItem) {
    _cartService.removeFromCart(cartItem);
    _cartController.sink.add(_cartService.items);
  }

  void clearCart() {
    _cartService.clearCart();
    _cartController.sink.add(_cartService.items);
  }

  void dispose() {
    _cartController.close();
  }
}

final cartBloc = CartBloc();
