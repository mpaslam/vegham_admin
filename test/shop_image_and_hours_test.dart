import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_admin/core/theme/app_theme.dart';
import 'package:vegham_admin/core/utils/image_url_helper.dart';
import 'package:vegham_admin/features/shops/models/business_hours_model.dart';
import 'package:vegham_admin/features/shops/models/shop_model.dart';
import 'package:vegham_admin/features/shops/widgets/shop_details_dialog.dart';

void main() {
  group('Shop image URL resolution', () {
    test('resolves /api/shops/images/:id without duplicating /api', () {
      expect(
        ImageUrlHelper.resolve('/api/shops/images/64f123abc'),
        'http://localhost:5001/api/shops/images/64f123abc',
      );
      expect(ImageUrlHelper.resolve(''), isNull);
      expect(ImageUrlHelper.resolve(null), isNull);
    });
  });

  group('BusinessHoursModel', () {
    test('parses 7 days and formats 24h times into 12h format', () {
      final hours = BusinessHoursModel.fromJsonNullable({
        'monday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
        'tuesday': {'isOpen': true, 'openTime': '08:30', 'closeTime': '20:45'},
        'wednesday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
        'thursday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
        'friday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '22:00'},
        'saturday': {'isOpen': true, 'openTime': '10:00', 'closeTime': '18:00'},
        'sunday': {'isOpen': false, 'openTime': null, 'closeTime': null},
      });

      expect(hours, isNotNull);
      expect(hours!.days.length, 7);
      expect(hours.openDaysCount, 6);
      expect(hours.days[0].dayLabel, 'Monday');
      expect(hours.days[0].formattedHours, '09:00 AM – 09:00 PM');
      expect(hours.days[1].formattedHours, '08:30 AM – 08:45 PM');
      expect(hours.days[6].dayLabel, 'Sunday');
      expect(hours.days[6].isOpen, isFalse);
      expect(hours.days[6].formattedHours, 'Closed');
    });

    test('returns null when businessHours is missing or empty', () {
      expect(BusinessHoursModel.fromJsonNullable(null), isNull);
      expect(BusinessHoursModel.fromJsonNullable({}), isNull);
    });
  });

  group('ShopDetailsDialog', () {
    testWidgets('displays 7-day business hours and handles missing hours', (
      WidgetTester tester,
    ) async {
      final shopWithHours = ShopModel.fromJson({
        '_id': 'shop-10',
        'shopName': 'Green Valley',
        'ownerName': 'Anita',
        'phone': '9876543210',
        'email': 'anita@example.com',
        'category': 'Vegetables',
        'address': '12 Market St',
        'deliveryZone': 'Kochi',
        'status': 'approved',
        'isActive': true,
        'businessHours': {
          'monday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
          'tuesday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
          'wednesday': {
            'isOpen': true,
            'openTime': '09:00',
            'closeTime': '21:00',
          },
          'thursday': {
            'isOpen': true,
            'openTime': '09:00',
            'closeTime': '21:00',
          },
          'friday': {'isOpen': true, 'openTime': '09:00', 'closeTime': '21:00'},
          'saturday': {
            'isOpen': true,
            'openTime': '09:00',
            'closeTime': '21:00',
          },
          'sunday': {'isOpen': false, 'openTime': null, 'closeTime': null},
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: ShopDetailsDialog(shop: shopWithHours)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Business Hours'), findsOneWidget);
      expect(find.text('6/7 days open'), findsOneWidget);
      expect(find.text('Monday'), findsOneWidget);
      expect(find.text('Sunday'), findsOneWidget);
      expect(find.text('09:00 AM – 09:00 PM'), findsNWidgets(6));
      expect(find.text('Closed'), findsNWidgets(2)); // badge + schedule text

      final shopWithoutHours = shopWithHours.copyWith(
        id: 'shop-11',
      );
      final emptyHoursShop = ShopModel.fromJson({
        '_id': shopWithoutHours.id,
        'shopName': 'Plain Shop',
        'ownerName': 'Ravi',
        'phone': '9000000000',
        'category': 'Grocery',
        'address': 'Main Rd',
        'deliveryZone': 'Adur',
        'status': 'pending',
        'isActive': true,
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: ShopDetailsDialog(shop: emptyHoursShop)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No business hours configured for this shop yet.'),
        findsOneWidget,
      );
    });
  });
}
