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
        if (constraints.maxWidth < 680) {
          return _buildMobileList(context);
        }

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

  Widget _buildMobileList(BuildContext context) {
    return Column(
      children: products.map((product) {
        final isBusy = loadingProductId == product.id;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProductThumbnail(
                    imageUrl: product.image,
                    category: product.category,
                    size: 48,
                    onTap: () =>
                        ProductImagePreviewDialog.show(context, product),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${product.shopName} • ${product.category}',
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
                  ProductStatusBadge(isAvailable: product.isAvailable),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  Text(
                    product.offerPrice != null
                        ? '${product.formattedOfferPrice} (was ${product.formattedSellingPrice})'
                        : product.formattedSellingPrice,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.neonGreen,
                    ),
                  ),
                  Text(
                    'Qty: ${product.quantity} ${product.unit}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              if (isBusy)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: loadingProductId != null
                          ? null
                          : () => onViewDetails(product),
                      child: const Text('View'),
                    ),
                    OutlinedButton(
                      onPressed: loadingProductId != null
                          ? null
                          : () => onToggleAvailability(product),
                      style: OutlinedButton.styleFrom(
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
                        size: 20,
                        color: AppColors.rejected,
                      ),
                      tooltip: 'Delete product',
                    ),
                  ],
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
