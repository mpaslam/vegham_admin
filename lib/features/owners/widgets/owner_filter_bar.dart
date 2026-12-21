import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class OwnerFilterBar extends StatelessWidget {
  final String selectedStatus;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onClearFilters;
  final bool hasActiveFilters;

  const OwnerFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.onClearFilters,
    required this.hasActiveFilters,
  });

  static const List<String> filterOptions = [
    'All Owners',
    'Active',
    'Inactive',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...filterOptions.map((option) {
          final selected = selectedStatus == option;
          return ChoiceChip(
            label: Text(option),
            selected: selected,
            onSelected: (_) => onStatusChanged(option),
            selectedColor: AppColors.lightGreen,
            labelStyle: TextStyle(
              color: selected ? AppColors.darkGreen : AppColors.primaryText,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
            side: BorderSide(
              color: selected ? AppColors.darkGreen : AppColors.border,
            ),
          );
        }),
        if (hasActiveFilters)
          OutlinedButton.icon(
            onPressed: onClearFilters,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
            label: const Text('Clear Filters'),
          ),
      ],
    );
  }
}
