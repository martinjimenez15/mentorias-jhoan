import 'package:my_store/src/models/cart_item.dart';
import 'package:my_store/src/models/product.dart';

class CartService {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addToCart(Product product) {
    for (var item in _items) {
      if (item.product.id == product.id) {
        item.quantity++;
        return;
      }
    }
    _items.add(CartItem(product: product));
  }

  void removeFromCart(CartItem cartItem) {
    _items.remove(cartItem);
  }

  void clearCart() {
    _items.clear();
  }

  double get totalPrice {
    return _items.fold(
      0,
      (total, current) => total + current.product.price * current.quantity,
    );
  }
}
