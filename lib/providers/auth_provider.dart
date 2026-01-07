import 'package:flutter/material.dart';
import '../services/odoo_service.dart';

class AuthProvider with ChangeNotifier {
  var _odooService = OdooService(baseUrl: 'http://localhost:8069'); // Default, can be changed
  int? _uid;
  String? _db;
  String? _password;
  String? _url;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _uid != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get uid => _uid;
  String? get db => _db;
  String? get password => _password;
  OdooService get odooService => _odooService;

  Future<bool> login(String url, String db, String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Update service URL if changed
      if (_url != url) {
        _url = url;
        _odooService = OdooService(baseUrl: url);
      }

      final uid = await _odooService.authenticate(db, username, password);
      _uid = uid;
      _db = db;
      _password = password;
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

  void logout() {
    _uid = null;
    _db = null;
    _password = null;
    notifyListeners();
  }
}
