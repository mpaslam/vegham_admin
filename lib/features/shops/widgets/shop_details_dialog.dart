import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/shop_status_badge.dart';
import '../models/shop_model.dart';

class ShopDetailsDialog extends StatelessWidget {
  final ShopModel shop;

  const ShopDetailsDialog({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.shopName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${shop.category} • ${shop.locationLabel}',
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
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ShopStatusBadge(status: shop.displayStatus),
                  if (shop.isApproved)
                    ShopStatusBadge(
                      status: shop.isActive ? 'Active' : 'Inactive',
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 18),
              const Text(
                'Shop Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              _infoRow('Shop ID', shop.id),
              _infoRow('Category', shop.category),
              _infoRow(
                'Delivery Zone',
                shop.deliveryZone.isNotEmpty ? shop.deliveryZone : '—',
              ),
              _infoRow('Address', shop.address.isNotEmpty ? shop.address : '—'),
              if (shop.latitude != null && shop.longitude != null)
                _infoRow(
                  'Coordinates',
                  '${shop.latitude!.toStringAsFixed(5)}, ${shop.longitude!.toStringAsFixed(5)}',
                ),
              _infoRow('Registered On', shop.formattedCreatedAt),
              const SizedBox(height: 16),
              const Text(
                'Owner Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              _infoRow(
                'Owner Name',
                shop.ownerName.isNotEmpty ? shop.ownerName : '—',
              ),
              _infoRow('Phone', shop.phone.isNotEmpty ? shop.phone : '—'),
              _infoRow('Email', shop.email.isNotEmpty ? shop.email : '—'),
              if (shop.isRejected && shop.rejectionReason.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.rejected.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.rejected.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rejection Reason',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.rejected,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shop.rejectionReason,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
                fontWeight: FontWeight.w500,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
