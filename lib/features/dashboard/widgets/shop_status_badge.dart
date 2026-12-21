import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ShopStatusBadge extends StatelessWidget {
  final String status;

  const ShopStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = status.toLowerCase();

    final Color color;
    switch (normalizedStatus) {
      case 'approved':
      case 'active':
        color = AppColors.approved;
        break;
      case 'pending':
        color = AppColors.pending;
        break;
      case 'rejected':
        color = AppColors.rejected;
        break;
      case 'inactive':
        color = AppColors.secondaryText;
        break;
      default:
        color = AppColors.secondaryText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
