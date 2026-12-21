import 'package:flutter/material.dart';

import '../../dashboard/widgets/dashboard_sidebar.dart';
import '../../dashboard/widgets/dashboard_header.dart';
import '../widgets/shop_filter_tabs.dart';
import '../widgets/shops_table.dart';

class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});

  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  String selectedStatus = 'All';

  final List<Map<String, String>> shops = [
    {
      'name': 'Fresh Mart',
      'owner': 'Test Owner',
      'category': 'Grocery',
      'location': 'Kochi',
      'status': 'Approved',
    },
    {
      'name': 'Green Basket',
      'owner': 'Rahul Kumar',
      'category': 'Vegetables',
      'location': 'Adur',
      'status': 'Pending',
    },
    {
      'name': 'Daily Needs',
      'owner': 'Arun Kumar',
      'category': 'Grocery',
      'location': 'Pathanamthitta',
      'status': 'Rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredShops = selectedStatus == 'All'
        ? shops
        : shops.where((shop) => shop['status'] == selectedStatus).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      body: Row(
        children: [
          const DashboardSidebar(),
          Expanded(
            child: Column(
              children: [
                const DashboardHeader(
                  title: 'Shops',
                  subtitle: 'Admin Panel / Shop Management',
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shop Management',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Manage shop registrations and approvals.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 28),

                        ShopFilterTabs(
                          selectedStatus: selectedStatus,
                          onChanged: (status) {
                            setState(() {
                              selectedStatus = status;
                            });
                          },
                        ),

                        const SizedBox(height: 24),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Shops (${filteredShops.length})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ShopsTable(shops: filteredShops),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
