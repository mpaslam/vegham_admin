import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/product_model.dart';
import 'product_image_preview_dialog.dart';
import 'product_status_badge.dart';
import 'product_thumbnail.dart';

class ProductDetailsDialog extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsDialog({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 660),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.category} • ${product.shopName}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProductThumbnail(
                imageUrl: product.image,
                category: product.category,
                width: double.infinity,
                height: 190,
                borderRadius: 12,
                onTap: () => ProductImagePreviewDialog.show(context, product),
              ),
              const SizedBox(height: 16),
              ProductStatusBadge(isAvailable: product.isAvailable),
              const SizedBox(height: 16),
              Text(
                product.description.isNotEmpty
                    ? product.description
                    : 'No description provided.',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 18),
              _detailRow('Product ID', product.id),
              _detailRow('Shop Name', product.shopName),
              if (product.shopOwnerName.isNotEmpty)
                _detailRow('Shop Owner', product.shopOwnerName),
              if (product.shopDeliveryZone.isNotEmpty)
                _detailRow('Delivery Zone', product.shopDeliveryZone),
              _detailRow('Category', product.category),
              _detailRow('Selling Price', product.formattedSellingPrice),
              _detailRow('Offer Price', product.formattedOfferPrice),
              _detailRow('Unit', product.unit),
              _detailRow(
                'Available Quantity',
                '${product.quantity} ${product.unit}',
              ),
              _detailRow(
                'Availability',
                product.isAvailable ? 'Available' : 'Unavailable',
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
