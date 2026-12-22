import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/shop_model.dart';
import 'shop_thumbnail.dart';

class ShopImagePreviewDialog extends StatelessWidget {
  final String? imageUrl;
  final String shopName;
  final String subtitle;

  const ShopImagePreviewDialog({
    super.key,
    required this.imageUrl,
    required this.shopName,
    this.subtitle = '',
  });

  static void showForShop(BuildContext context, ShopModel shop) {
    showDialog<void>(
      context: context,
      builder: (_) => ShopImagePreviewDialog(
        imageUrl: shop.shopImage,
        shopName: shop.shopName,
        subtitle: '${shop.category} • ${shop.locationLabel}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shopName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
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
              Flexible(
                child: Center(
                  child: ShopThumbnail(
                    imageUrl: imageUrl,
                    shopName: shopName,
                    width: 560,
                    height: 380,
                    borderRadius: 14,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
