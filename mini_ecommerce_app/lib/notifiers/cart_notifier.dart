// Notifier for cart state management.
//-----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:mini_ecommerce_app/model/cart_item.dart';
import 'package:mini_ecommerce_app/model/product.dart';


class CartNotifier with ChangeNotifier {
  final Map<String, CartItem> _cart = {};

  List<CartItem> get cartItems => _cart.values.toList();
  double get cartTotal => _cart.values.fold(0.0, (sum, item) => sum + item.product.price * item.quantity);
  
  void addProductToCart(Product product) {
    if (_cart.containsKey(product.id)) {
      _cart[product.id]!.quantity++;
    } else {
      _cart[product.id] = CartItem(product: product);
    }
    notifyListeners();
  }

  void removeProductFromCart(String productId) {
    if (_cart.containsKey(productId)) {
      _cart.remove(productId);
      notifyListeners();
    }
  }
  
  void updateProductQuantity(String productId, int newQuantity) {
    if (_cart.containsKey(productId)) {
      if (newQuantity <= 0) {
        removeProductFromCart(productId);
      } else {
        _cart[productId]!.quantity = newQuantity;
        notifyListeners();
      }
    }
  }
  
  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}