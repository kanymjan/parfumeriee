import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  String selectedSize;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize = '50 мл',
  });

  double get total => product.price * quantity;
}
