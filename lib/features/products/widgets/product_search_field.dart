import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ProductSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const ProductSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search products by name, category or shop...',
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.secondaryText,
          size: 20,
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: onClear,
                icon: const Icon(
                  Icons.close,
                  color: AppColors.secondaryText,
                  size: 18,
                ),
                tooltip: 'Clear search',
              )
            : null,
      ),
    );
  }
}
