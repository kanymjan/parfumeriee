import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get total => _items.fold(0, (sum, i) => sum + i.total);

  void addItem(Product product, {String size = '50 мл'}) {
    final idx = _items.indexWhere(
      (i) => i.product.id == product.id && i.selectedSize == size,
    );
    if (idx >= 0) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItem(product: product, selectedSize: size));
    }
    notifyListeners();
  }

  void removeItem(String productId, String size) {
    _items.removeWhere(
      (i) => i.product.id == productId && i.selectedSize == size,
    );
    notifyListeners();
  }

  void increment(String productId, String size) {
    final idx = _items.indexWhere(
      (i) => i.product.id == productId && i.selectedSize == size,
    );
    if (idx >= 0) {
      _items[idx].quantity++;
      notifyListeners();
    }
  }

  void decrement(String productId, String size) {
    final idx = _items.indexWhere(
      (i) => i.product.id == productId && i.selectedSize == size,
    );
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
