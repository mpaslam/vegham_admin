import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ShopFilterTabs extends StatelessWidget {
  final String selectedStatus;
  final ValueChanged<String> onChanged;

  const ShopFilterTabs({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  static const statuses = ['All', 'Pending', 'Approved', 'Rejected'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: statuses.map((status) {
        final selected = selectedStatus == status;

        return ChoiceChip(
          label: Text(status),
          selected: selected,
          onSelected: (_) => onChanged(status),
          selectedColor: AppColors.lightGreen,
          labelStyle: TextStyle(
            color: selected ? AppColors.darkGreen : AppColors.primaryText,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
          side: BorderSide(
            color: selected ? AppColors.darkGreen : AppColors.border,
          ),
        );
      }).toList(),
    );
  }
}
