import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class OwnerStatusBadge extends StatelessWidget {
  final String status;

  const OwnerStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();

    final Color color;
    switch (normalized) {
      case 'approved':
      case 'active':
        color = AppColors.approved;
        break;
      case 'pending':
        color = AppColors.pending;
        break;
      case 'rejected':
      case 'inactive':
        color = AppColors.rejected;
        break;
      case 'no shop':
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
