import 'package:flutter/material.dart';
import 'shop_status_badge.dart';

class ShopsTable extends StatelessWidget {
  final List<Map<String, String>> shops;

  const ShopsTable({super.key, required this.shops});

  @override
  Widget build(BuildContext context) {
    if (shops.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: Text('No shops found')),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
        columns: const [
          DataColumn(label: Text('Shop Name')),
          DataColumn(label: Text('Owner')),
          DataColumn(label: Text('Category')),
          DataColumn(label: Text('Location')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Action')),
        ],
        rows: shops.map((shop) {
          return DataRow(
            cells: [
              DataCell(Text(shop['name'] ?? '')),
              DataCell(Text(shop['owner'] ?? '')),
              DataCell(Text(shop['category'] ?? '')),
              DataCell(Text(shop['location'] ?? '')),
              DataCell(ShopStatusBadge(status: shop['status'] ?? '')),
              DataCell(
                TextButton(
                  onPressed: () {
                    // Shop details will be implemented later.
                  },
                  child: const Text('View'),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
