import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vegham_admin/core/network/api_client.dart';
import 'package:vegham_admin/core/storage/token_storage.dart';
import 'package:vegham_admin/features/auth/repository/auth_repository.dart';
import 'package:vegham_admin/features/dashboard/repository/dashboard_repository.dart';
import 'package:vegham_admin/features/owners/repository/owner_repository.dart';
import 'package:vegham_admin/features/products/repository/product_repository.dart';
import 'package:vegham_admin/features/shops/repository/shops_repository.dart';
import 'package:vegham_admin/main.dart';

String _buildMockJwt({
  String id = 'admin-1',
  String role = 'admin',
  int? expSecondsFromNow = 3600,
}) {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256'})));
  final payloadMap = <String, dynamic>{
    'id': id,
    'role': role,
    if (expSecondsFromNow != null)
      'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + expSecondsFromNow,
  };
  final payload = base64Url.encode(utf8.encode(jsonEncode(payloadMap)));
  return '$header.$payload.signature';
}

({
  AuthRepository authRepo,
  DashboardRepository dashboardRepo,
  ShopsRepository shopsRepo,
  ProductRepository productRepo,
  OwnerRepository ownerRepo,
}) _createRepositories(MockClient client) {
  final storage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: storage, client: client);
  return (
    authRepo: AuthRepository(apiClient: apiClient, tokenStorage: storage),
    dashboardRepo: DashboardRepository(apiClient: apiClient),
    shopsRepo: ShopsRepository(apiClient: apiClient),
    productRepo: ProductRepository(apiClient: apiClient),
    ownerRepo: OwnerRepository(apiClient: apiClient),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Unauthenticated user redirects to LoginScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repos = _createRepositories(
      MockClient((_) async => http.Response('{}', 200)),
    );

    await tester.pumpWidget(
      VeghamAdminApp(
        authRepository: repos.authRepo,
        dashboardRepository: repos.dashboardRepo,
        shopsRepository: repos.shopsRepo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets(
      'Dashboard & Shops integrate with APIs, approve, reject, and toggle active status',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': _buildMockJwt(role: 'admin'),
      'auth_user': jsonEncode({
        'id': 'admin-1',
        'name': 'Vegham Admin',
        'email': 'admin@example.com',
        'role': 'admin',
      }),
    });

    final mockShops = <Map<String, dynamic>>[
      {
        '_id': 'shop-1',
        'shopName': 'Fresh Mart',
        'ownerName': 'Test Owner',
        'owner': {
          '_id': 'own-1',
          'name': 'Test Owner',
          'email': 'test@example.com',
        },
        'phone': '9876543210',
        'email': 'fresh@example.com',
        'category': 'Grocery',
        'address': 'MG Road, Kochi',
        'deliveryZone': 'Kochi',
        'status': 'approved',
        'isActive': true,
        'rejectionReason': '',
      },
      {
        '_id': 'shop-2',
        'shopName': 'Green Basket',
        'ownerName': 'Rahul Kumar',
        'owner': {
          '_id': 'own-2',
          'name': 'Rahul Kumar',
          'email': 'rahul@example.com',
        },
        'phone': '9876543211',
        'email': 'green@example.com',
        'category': 'Vegetables',
        'address': 'Main Market, Adur',
        'deliveryZone': 'Adur',
        'status': 'pending',
        'isActive': true,
        'rejectionReason': '',
      },
    ];

    final repos = _createRepositories(
      MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/admin/dashboard/stats')) {
          final total = mockShops.length;
          final pending =
              mockShops.where((s) => s['status'] == 'pending').length;
          final approved =
              mockShops.where((s) => s['status'] == 'approved').length;
          final rejected =
              mockShops.where((s) => s['status'] == 'rejected').length;
          final active = mockShops
              .where((s) => s['status'] == 'approved' && s['isActive'] == true)
              .length;
          final inactive = mockShops
              .where((s) => s['status'] == 'approved' && s['isActive'] == false)
              .length;

          return http.Response(
            jsonEncode({
              'success': true,
              'stats': {
                'shops': {
                  'total': total,
                  'pending': pending,
                  'approved': approved,
                  'rejected': rejected,
                  'active': active,
                  'inactive': inactive,
                },
                'products': {
                  'total': 12,
                  'available': 10,
                  'unavailable': 2,
                },
              },
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/shops')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'count': mockShops.length,
              'shops': mockShops,
            }),
            200,
          );
        }

        if (request.method == 'PATCH' &&
            path.endsWith('/admin/shops/shop-2/approve')) {
          mockShops[1]['status'] = 'approved';
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Shop approved successfully',
              'shop': mockShops[1],
            }),
            200,
          );
        }

        if (request.method == 'PATCH' &&
            path.endsWith('/admin/shops/shop-1/active-status')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          mockShops[0]['isActive'] = body['isActive'];
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Updated',
              'shop': mockShops[0],
            }),
            200,
          );
        }

        return http.Response('{"message": "Not found"}', 404);
      }),
    );

    await tester.pumpWidget(
      VeghamAdminApp(
        authRepository: repos.authRepo,
        dashboardRepository: repos.dashboardRepo,
        shopsRepository: repos.shopsRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard shows live stats from API
    expect(find.text('Dashboard Overview'), findsOneWidget);
    expect(find.text('12'), findsWidgets);
    expect(find.text('Fresh Mart'), findsOneWidget);
    expect(find.text('Green Basket'), findsWidgets);

    // Navigate to Shops
    await tester.tap(find.text('Shops').first);
    await tester.pumpAndSettle();

    expect(find.text('Shop Management'), findsOneWidget);
    expect(find.text('Shops (2)'), findsOneWidget);

    // Filter Pending -> Green Basket
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Shops (1)'), findsOneWidget);

    // Approve Green Basket
    await tester.ensureVisible(find.text('Approve'));
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Shop approved successfully.'), findsOneWidget);
    expect(find.text('Shops (0)'), findsOneWidget);

    // Switch to Approved -> Deactivate Fresh Mart
    await tester.tap(find.widgetWithText(ChoiceChip, 'Approved'));
    await tester.pumpAndSettle();
    expect(find.text('Shops (2)'), findsOneWidget);

    await tester.ensureVisible(find.text('Deactivate').first);
    await tester.tap(find.text('Deactivate').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Deactivate'));
    await tester.pumpAndSettle();

    expect(find.text('Shop deactivated successfully.'), findsOneWidget);
  });

  testWidgets('401 Unauthorized on Dashboard logs out and redirects to Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': _buildMockJwt(role: 'admin'),
      'auth_user': jsonEncode({
        'id': 'admin-1',
        'name': 'Vegham Admin',
        'email': 'admin@example.com',
        'role': 'admin',
      }),
    });

    final repos = _createRepositories(
      MockClient((_) async {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Token expired'}),
          401,
        );
      }),
    );

    await tester.pumpWidget(
      VeghamAdminApp(
        authRepository: repos.authRepo,
        dashboardRepository: repos.dashboardRepo,
        shopsRepository: repos.shopsRepo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(await TokenStorage().getToken(), isNull);
  });

  testWidgets(
      'Products integrates with backend APIs: load, details, availability, delete',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': _buildMockJwt(role: 'admin'),
      'auth_user': jsonEncode({
        'id': 'admin-1',
        'name': 'Vegham Admin',
        'email': 'admin@example.com',
        'role': 'admin',
      }),
    });

    final mockProducts = <Map<String, dynamic>>[
      {
        '_id': 'prod-1',
        'name': 'Fresh Tomato',
        'description': 'Farm fresh tomatoes',
        'category': 'Vegetables',
        'sellingPrice': 40,
        'offerPrice': 35,
        'unit': 'kg',
        'quantity': 50,
        'isAvailable': true,
        'shop': {
          '_id': 'shop-1',
          'shopName': 'Fresh Mart',
          'ownerName': 'Test Owner',
          'deliveryZone': 'Kochi',
        },
      },
      {
        '_id': 'prod-2',
        'name': 'Fresh Milk',
        'description': 'Toned cow milk',
        'category': 'Dairy',
        'sellingPrice': 60,
        'offerPrice': null,
        'unit': 'litre',
        'quantity': 0,
        'isAvailable': false,
        'shop': {
          '_id': 'shop-2',
          'shopName': 'Green Basket',
          'ownerName': 'Rahul Kumar',
          'deliveryZone': 'Adur',
        },
      },
    ];

    final repos = _createRepositories(
      MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/admin/dashboard/stats')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'stats': {
                'shops': {
                  'total': 2,
                  'pending': 0,
                  'approved': 2,
                  'rejected': 0,
                  'active': 2,
                  'inactive': 0,
                },
                'products': {'total': 2, 'available': 1, 'unavailable': 1},
              },
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/shops')) {
          return http.Response(
            jsonEncode({'success': true, 'count': 0, 'shops': []}),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/products')) {
          final avail = request.url.queryParameters['availability'];
          var filtered = mockProducts.toList();
          if (avail == 'available') {
            filtered = filtered.where((p) => p['isAvailable'] == true).toList();
          } else if (avail == 'unavailable') {
            filtered =
                filtered.where((p) => p['isAvailable'] == false).toList();
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'count': filtered.length,
              'total': filtered.length,
              'pagination': {
                'total': filtered.length,
                'page': 1,
                'limit': 10,
                'totalPages': 1,
                'hasNextPage': false,
                'hasPrevPage': false,
              },
              'products': filtered,
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/products/prod-1')) {
          return http.Response(
            jsonEncode({'success': true, 'product': mockProducts[0]}),
            200,
          );
        }

        if (request.method == 'PATCH' &&
            path.endsWith('/admin/products/prod-1/availability')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          mockProducts[0]['isAvailable'] = body['isAvailable'];
          return http.Response(
            jsonEncode({'success': true, 'product': mockProducts[0]}),
            200,
          );
        }

        if (request.method == 'DELETE' &&
            path.endsWith('/admin/products/prod-2')) {
          mockProducts.removeWhere((p) => p['_id'] == 'prod-2');
          return http.Response(
            jsonEncode({'success': true, 'message': 'Product deleted'}),
            200,
          );
        }

        return http.Response('{"message": "Not found"}', 404);
      }),
    );

    await tester.pumpWidget(
      VeghamAdminApp(
        authRepository: repos.authRepo,
        dashboardRepository: repos.dashboardRepo,
        shopsRepository: repos.shopsRepo,
        productRepository: repos.productRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Products
    await tester.tap(find.text('Products').first);
    await tester.pumpAndSettle();

    expect(find.text('Products Management'), findsOneWidget);
    expect(find.text('Products (2 of 2)'), findsOneWidget);

    // View details of Fresh Tomato (fetches GET /admin/products/prod-1)
    await tester.ensureVisible(find.text('View').first);
    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();
    expect(find.text('prod-1'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Close'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Close'));
    await tester.pumpAndSettle();

    // Toggle availability of Fresh Tomato
    await tester.ensureVisible(find.text('Mark Unavailable').first);
    await tester.tap(find.text('Mark Unavailable').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Mark Unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Product marked as Unavailable.'), findsOneWidget);

    // Delete Fresh Milk
    await tester.ensureVisible(find.byIcon(Icons.delete_outline).last);
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Product deleted successfully.'), findsOneWidget);
    expect(find.text('Products (1 of 1)'), findsOneWidget);
  });

  testWidgets(
      'Owners integrates with backend APIs: load, details, and status update',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': _buildMockJwt(role: 'admin'),
      'auth_user': jsonEncode({
        'id': 'admin-1',
        'name': 'Vegham Admin',
        'email': 'admin@example.com',
        'role': 'admin',
      }),
    });

    final mockOwners = <Map<String, dynamic>>[
      {
        '_id': 'own-1',
        'name': 'Test Owner',
        'email': 'test@example.com',
        'role': 'owner',
        'isActive': true,
        'createdAt': '2026-12-12T00:00:00.000Z',
        'updatedAt': '2026-12-18T00:00:00.000Z',
        'shop': {
          '_id': 'shop-1',
          'shopName': 'Fresh Mart',
          'phone': '9876543210',
          'category': 'Grocery',
          'address': 'MG Road, Kochi',
          'deliveryZone': 'Kochi',
          'status': 'approved',
        },
      },
      {
        '_id': 'own-2',
        'name': 'Nikhil',
        'email': 'nikhil@example.com',
        'role': 'owner',
        'isActive': false,
        'createdAt': '2026-12-18T00:00:00.000Z',
        'updatedAt': '2026-12-18T00:00:00.000Z',
        'shop': null,
      },
    ];

    final repos = _createRepositories(
      MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/admin/dashboard/stats')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'stats': {
                'shops': {
                  'total': 1,
                  'pending': 0,
                  'approved': 1,
                  'rejected': 0,
                  'active': 1,
                  'inactive': 0,
                },
                'products': {'total': 0, 'available': 0, 'unavailable': 0},
              },
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/shops')) {
          return http.Response(
            jsonEncode({'success': true, 'count': 0, 'shops': []}),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/owners')) {
          final status = request.url.queryParameters['status'];
          var filtered = mockOwners.toList();
          if (status == 'active') {
            filtered = filtered.where((o) => o['isActive'] == true).toList();
          } else if (status == 'inactive') {
            filtered = filtered.where((o) => o['isActive'] == false).toList();
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'count': filtered.length,
              'total': filtered.length,
              'pagination': {
                'total': filtered.length,
                'page': 1,
                'limit': 10,
                'totalPages': 1,
                'hasNextPage': false,
                'hasPrevPage': false,
              },
              'owners': filtered,
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/admin/owners/own-2')) {
          return http.Response(
            jsonEncode({'success': true, 'owner': mockOwners[1]}),
            200,
          );
        }

        if (request.method == 'PATCH' &&
            path.endsWith('/admin/owners/own-2/status')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          mockOwners[1]['isActive'] = body['isActive'];
          return http.Response(
            jsonEncode({'success': true, 'owner': mockOwners[1]}),
            200,
          );
        }

        return http.Response('{"message": "Not found"}', 404);
      }),
    );

    await tester.pumpWidget(
      VeghamAdminApp(
        authRepository: repos.authRepo,
        dashboardRepository: repos.dashboardRepo,
        shopsRepository: repos.shopsRepo,
        productRepository: repos.productRepo,
        ownerRepository: repos.ownerRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Owners
    await tester.tap(find.text('Shop Owners').first);
    await tester.pumpAndSettle();

    expect(find.text('Owners Management'), findsOneWidget);
    expect(find.text('Owners (2 of 2)'), findsOneWidget);

    // Filter Inactive -> Nikhil
    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Owners (1 of 1)'), findsOneWidget);

    // View Details for Nikhil (GET /admin/owners/own-2)
    await tester.ensureVisible(find.text('View Details').first);
    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();
    expect(find.text('No shop registered for this owner yet.'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Close'));
    await tester.pumpAndSettle();

    // Activate Nikhil (PATCH /admin/owners/own-2/status)
    await tester.ensureVisible(find.text('Activate').first);
    await tester.tap(find.text('Activate').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Activate'));
    await tester.pumpAndSettle();
    expect(find.text('Owner account activated successfully.'), findsOneWidget);
    expect(find.text('Owners (0 of 0)'), findsOneWidget);
  });
}
