import 'package:flutter/foundation.dart';
import 'package:mini_ecommerce_app/model/cart_item.dart';
import 'package:mini_ecommerce_app/model/product.dart';



class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addItem(Product product) {
    int index = _items.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }
}