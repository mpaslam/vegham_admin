import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/product_model.dart';
import 'product_image_preview_dialog.dart';
import 'product_status_badge.dart';
import 'product_thumbnail.dart';

class ProductsTable extends StatelessWidget {
  final List<ProductModel> products;
  final String? loadingProductId;
  final ValueChanged<ProductModel> onViewDetails;
  final ValueChanged<ProductModel> onToggleAvailability;
  final ValueChanged<ProductModel> onDelete;

  const ProductsTable({
    super.key,
    required this.products,
    this.loadingProductId,
    required this.onViewDetails,
    required this.onToggleAvailability,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: AppColors.secondaryText,
              ),
              SizedBox(height: 12),
              Text(
                'No products match your search or filters.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.tableHeader),
              columnSpacing: 18,
              horizontalMargin: 16,
              dataRowMinHeight: 62,
              dataRowMaxHeight: 74,
              columns: const [
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('Shop Name')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Selling Price')),
                DataColumn(label: Text('Offer Price')),
                DataColumn(label: Text('Unit')),
                DataColumn(label: Text('Quantity')),
                DataColumn(label: Text('Availability')),
                DataColumn(label: Text('Actions')),
              ],
              rows: products.map((product) {
                final isBusy = loadingProductId == product.id;

                return DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 230,
                        child: Row(
                          children: [
                            ProductThumbnail(
                              imageUrl: product.image,
                              category: product.category,
                              onTap: () => ProductImagePreviewDialog.show(
                                context,
                                product,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    product.description.isNotEmpty
                                        ? product.description
                                        : 'No description provided',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.secondaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(Text(product.shopName)),
                    DataCell(Text(product.category)),
                    DataCell(
                      Text(
                        product.formattedSellingPrice,
                        style: product.offerPrice != null
                            ? const TextStyle(
                                color: AppColors.secondaryText,
                                decoration: TextDecoration.lineThrough,
                              )
                            : const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                      ),
                    ),
                    DataCell(
                      Text(
                        product.formattedOfferPrice,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: product.offerPrice != null
                              ? AppColors.darkGreen
                              : AppColors.secondaryText,
                        ),
                      ),
                    ),
                    DataCell(Text(product.unit)),
                    DataCell(Text('${product.quantity}')),
                    DataCell(
                      ProductStatusBadge(isAvailable: product.isAvailable),
                    ),
                    DataCell(
                      isBusy
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: loadingProductId != null
                                      ? null
                                      : () => onViewDetails(product),
                                  child: const Text('View'),
                                ),
                                TextButton(
                                  onPressed: loadingProductId != null
                                      ? null
                                      : () => onToggleAvailability(product),
                                  style: TextButton.styleFrom(
                                    foregroundColor: product.isAvailable
                                        ? AppColors.pending
                                        : AppColors.approved,
                                  ),
                                  child: Text(
                                    product.isAvailable
                                        ? 'Mark Unavailable'
                                        : 'Mark Available',
                                  ),
                                ),
                                IconButton(
                                  onPressed: loadingProductId != null
                                      ? null
                                      : () => onDelete(product),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 19,
                                    color: AppColors.rejected,
                                  ),
                                  tooltip: 'Delete product',
                                ),
                              ],
                            ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
