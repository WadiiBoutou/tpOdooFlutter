import 'dart:convert';
import 'package:http/http.dart' as http;

class OdooService {
  final String baseUrl;
  final http.Client _client = http.Client();

  OdooService({required this.baseUrl});

  /// Authenticate user and return UID
  Future<int> authenticate(String db, String login, String password) async {
    final url = Uri.parse('$baseUrl/jsonrpc');
    final payload = {
      'jsonrpc': '2.0',
      'method': 'call',
      'params': {
        'service': 'common',
        'method': 'authenticate',
        'args': [db, login, password, {}],
      },
      'id': DateTime.now().millisecondsSinceEpoch,
    };

    try {
      print('Auth Payload: $payload');
      final response = await _client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      print('Auth Response: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['error'] != null) {
          throw Exception('Odoo Error: ${result['error']['data']['message']}');
        }
        final uid = result['result'];
        if (uid is int) {
          return uid;
        } else {
          throw Exception('Authentication failed');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Execute a method on a model (search_read, create, etc.)
  Future<dynamic> callKw({
    required String db,
    required int uid,
    required String password,
    required String model,
    required String method,
    required List args,
    Map<String, dynamic>? kwargs,
  }) async {
    final url = Uri.parse('$baseUrl/jsonrpc');
    final payload = {
      'jsonrpc': '2.0',
      'method': 'call',
      'params': {
        'service': 'object',
        'method': 'execute_kw',
        'args': [db, uid, password, model, method, args, kwargs ?? {}],
      },
      'id': DateTime.now().millisecondsSinceEpoch,
    };

    try {
      final response = await _client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['error'] != null) {
          throw Exception('Odoo Error: ${result['error']['data']['debug'] ?? result['error']['message']}');
        }
        return result['result'];
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
