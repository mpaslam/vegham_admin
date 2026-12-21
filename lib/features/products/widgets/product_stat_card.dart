import 'package:flutter/material.dart';

import '../../dashboard/widgets/dashboard_stat_card.dart';

class ProductStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? description;

  const ProductStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardStatCard(
      title: title,
      value: value,
      icon: icon,
      color: color,
      description: description,
    );
  }
}
