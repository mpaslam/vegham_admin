import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../repository/product_repository.dart';

class ProductFilterBar extends StatelessWidget {
  final String selectedAvailability;
  final String? selectedCategory;
  final ValueChanged<String> onAvailabilityChanged;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onClearFilters;
  final bool hasActiveFilters;

  const ProductFilterBar({
    super.key,
    required this.selectedAvailability,
    required this.selectedCategory,
    required this.onAvailabilityChanged,
    required this.onCategoryChanged,
    required this.onClearFilters,
    required this.hasActiveFilters,
  });

  static const List<String> availabilityOptions = [
    'All Products',
    'Available',
    'Unavailable',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...availabilityOptions.map((option) {
          final selected = selectedAvailability == option;
          return ChoiceChip(
            label: Text(option),
            selected: selected,
            onSelected: (_) => onAvailabilityChanged(option),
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
        SizedBox(
          width: 210,
          child: DropdownButtonFormField<String?>(
            initialValue: selectedCategory,
            isExpanded: true,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              hintText: 'All Categories',
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All Categories'),
              ),
              ...ProductRepository.categories.map(
                (category) => DropdownMenuItem<String?>(
                  value: category,
                  child: Text(category),
                ),
              ),
            ],
            onChanged: onCategoryChanged,
          ),
        ),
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
