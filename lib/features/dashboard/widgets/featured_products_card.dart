import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/image_url_helper.dart';
import '../../products/models/product_model.dart';
import '../models/dashboard_stats.dart';

class FeaturedProductsCard extends StatelessWidget {
  final DashboardStats stats;

  const FeaturedProductsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final products = stats.topProducts.take(3).toList();
    final maxQty = math.max(
      1,
      products.fold<int>(0, (prev, p) => math.max(prev, p.quantity)),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.pending,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Catalog Highlights',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/products'),
                child: const Text('View All →'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (products.isEmpty)
            _buildFallbackSummary(context)
          else
            Column(
              children: products.map((product) {
                return _ProductHighlightRow(
                  product: product,
                  ratio: (product.quantity / maxQty).clamp(0.15, 1.0),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildFallbackSummary(BuildContext context) {
    final total = math.max(1, stats.totalProducts);
    final availableRatio = (stats.availableProducts / total).clamp(0.0, 1.0);
    final unavailableRatio =
        (stats.unavailableProducts / total).clamp(0.0, 1.0);

    return Column(
      children: [
        _MetricProgressRow(
          label: 'Available Products',
          value: '${stats.availableProducts}',
          ratio: availableRatio,
          color: AppColors.neonGreen,
        ),
        const SizedBox(height: 14),
        _MetricProgressRow(
          label: 'Unavailable Products',
          value: '${stats.unavailableProducts}',
          ratio: unavailableRatio,
          color: AppColors.pending,
        ),
        const SizedBox(height: 14),
        _MetricProgressRow(
          label: 'Active Shops',
          value: '${stats.activeShops}',
          ratio: stats.totalShops > 0
              ? (stats.activeShops / stats.totalShops).clamp(0.0, 1.0)
              : 0.0,
          color: AppColors.infoBlue,
        ),
      ],
    );
  }
}

class _ProductHighlightRow extends StatelessWidget {
  final ProductModel product;
  final double ratio;

  const _ProductHighlightRow({required this.product, required this.ratio});

  @override
  Widget build(BuildContext context) {
    final imageUrl = ImageUrlHelper.resolve(product.image ?? '');
    final price = product.offerPrice ?? product.sellingPrice;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 40,
              width: 40,
              color: AppColors.lightGreen,
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.eco_rounded,
                        color: AppColors.neonGreen,
                        size: 20,
                      ),
                    )
                  : const Icon(
                      Icons.eco_rounded,
                      color: AppColors.neonGreen,
                      size: 20,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${price.toStringAsFixed(0)}  •  Stock: ${product.quantity} ${product.unit}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 78,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 7,
                backgroundColor: AppColors.surfaceElevated,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.neonGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricProgressRow extends StatelessWidget {
  final String label;
  final String value;
  final double ratio;
  final Color color;

  const _MetricProgressRow({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
