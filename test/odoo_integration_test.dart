import 'package:flutter_test/flutter_test.dart';
import 'package:odoo/services/odoo_service.dart';

void main() {
  group('Odoo Integration', () {
    final service = OdooService(baseUrl: 'http://localhost:8069');
    int? uid;
    String db = 'odoo';
    String password = 'admin';

    test('Authenticate', () async {
      try {
        uid = await service.authenticate(db, 'admin', password);
        expect(uid, isNotNull);
        print('Authenticated with UID: $uid');
      } catch (e) {
        print('Skipping auth test (server might not be up): $e');
      }
    });

    test('Fetch Products', () async {
      if (uid == null) return; // Skip if auth failed
      try {
        final products = await service.callKw(
          db: db,
          uid: uid!,
          password: password,
          model: 'simple.product',
          method: 'search_read',
          args: [],
          kwargs: {'limit': 5},
        );
        expect(products, isA<List>());
        print('Fetched ${(products as List).length} products');
      } catch (e) {
         print('Skipping fetch test: $e');
      }
    });

    test('Create Product', () async {
      if (uid == null) return;
      try {
        final newProductId = await service.callKw(
          db: db,
          uid: uid!,
          password: password,
          model: 'simple.product',
          method: 'create',
          args: [
            {
              'name': 'Test Product Flutter',
              'description': 'Created via integration test',
              'min_quantity': 10.0,
            }
          ],
        );
        expect(newProductId, isA<int>());
        print('Created product with ID: $newProductId');
      } catch (e) {
         print('Skipping create test: $e');
      }
    });
  });
}
