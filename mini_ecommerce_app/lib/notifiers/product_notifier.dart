// Notifier for product data.
//-----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:mini_ecommerce_app/model/product.dart';
import 'package:mini_ecommerce_app/services/firestore_services.dart';



class ProductNotifier with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<Product> _products = [];
  String _searchQuery = '';

  List<Product> get products => _products;
  String get searchQuery => _searchQuery;

  ProductNotifier() {
    _firestoreService.getProducts().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    if (_searchQuery.isEmpty) {
      return _products;
    }
    return _products.where((product) =>
        product.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }
}