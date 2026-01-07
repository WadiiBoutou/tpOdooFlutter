import 'package:flutter/material.dart';
import '../services/odoo_service.dart';
import 'auth_provider.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final AuthProvider _authProvider;
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  ProductProvider(this._authProvider);

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProducts() async {
    if (!_authProvider.isAuthenticated) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authProvider.odooService.callKw(
        db: _authProvider.db!,
        uid: _authProvider.uid!,
        password: _authProvider.password!,
        model: 'simple.product',
        method: 'search_read',
        args: [], // Empty domain = all records
        kwargs: {
          'fields': ['name', 'description', 'quantity', 'min_quantity', 'alert_triggered'],
        },
      );

      final List<dynamic> data = result as List<dynamic>;
      _products = data.map((json) => Product.fromJson(json)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> addProduct(String name, String description, double minQuantity) async {
    if (!_authProvider.isAuthenticated) return false;

    _isLoading = true;
    notifyListeners();

    try {
      await _authProvider.odooService.callKw(
        db: _authProvider.db!,
        uid: _authProvider.uid!,
        password: _authProvider.password!,
        model: 'simple.product',
        method: 'create',
        args: [
          {
            'name': name,
            'description': description,
            'min_quantity': minQuantity,
          }
        ],
      );

      await fetchProducts(); // Refresh list
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  Future<bool> deleteProduct(int productId) async {
    if (!_authProvider.isAuthenticated) return false;

    try {
      await _authProvider.odooService.callKw(
        db: _authProvider.db!,
        uid: _authProvider.uid!,
        password: _authProvider.password!,
        model: 'simple.product',
        method: 'unlink',
        args: [
          [productId] // IDs list
        ],
      );

      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
