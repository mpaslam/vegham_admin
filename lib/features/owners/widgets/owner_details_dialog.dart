import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shops/widgets/business_hours_card.dart';
import '../../shops/widgets/shop_image_preview_dialog.dart';
import '../../shops/widgets/shop_thumbnail.dart';
import '../models/owner_model.dart';
import 'owner_status_badge.dart';

class OwnerDetailsDialog extends StatelessWidget {
  final OwnerModel owner;
  final VoidCallback? onViewShop;

  const OwnerDetailsDialog({super.key, required this.owner, this.onViewShop});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.lightGreen,
                    child: Text(
                      owner.initials,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          owner.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          owner.email,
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OwnerStatusBadge(
                    status: owner.isActive ? 'Active' : 'Inactive',
                  ),
                  OwnerStatusBadge(status: owner.shopStatus),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 18),
              _sectionTitle('Personal Information'),
              _infoRow('Owner Name', owner.name),
              _infoRow('Email', owner.email),
              _infoRow('Phone', owner.phone),
              _infoRow(
                'Account Status',
                owner.isActive ? 'Active' : 'Inactive',
              ),
              const SizedBox(height: 16),
              _sectionTitle('Shop Information'),
              if (owner.hasShop) ...[
                Row(
                  children: [
                    ShopThumbnail(
                      imageUrl: owner.shopImage,
                      shopName: owner.shopName!,
                      size: 56,
                      borderRadius: 12,
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (_) => ShopImagePreviewDialog(
                            imageUrl: owner.shopImage,
                            shopName: owner.shopName!,
                            subtitle:
                                '${owner.shopCategory ?? ''} • ${owner.deliveryZone ?? ''}',
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            owner.shopName!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${owner.shopCategory ?? '—'} • ${owner.deliveryZone ?? '—'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _infoRow('Shop Name', owner.shopName!),
                _infoRow('Category', owner.shopCategory ?? '—'),
                _infoRow('Address', owner.shopAddress ?? '—'),
                _infoRow('Delivery Zone', owner.deliveryZone ?? '—'),
                _infoRow('Shop Approval', owner.shopStatus),
                const SizedBox(height: 14),
                BusinessHoursCard(businessHours: owner.businessHours),
              ] else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.tableHeader,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'No shop registered for this owner yet.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              _sectionTitle('Account Information'),
              _infoRow('Owner ID', owner.id),
              _infoRow('Registration Date', owner.registeredDate),
              _infoRow('Last Updated', owner.lastUpdatedDate),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (owner.hasShop && onViewShop != null) ...[
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onViewShop!();
                      },
                      icon: const Icon(Icons.storefront_outlined, size: 17),
                      label: const Text('View Shop'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryText,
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
