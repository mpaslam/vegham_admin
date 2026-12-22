import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shops/bloc/shops_bloc.dart';
import '../../shops/bloc/shops_event.dart';
import '../../shops/models/shop_model.dart';
import '../../shops/widgets/confirm_action_dialog.dart';
import '../../shops/widgets/shop_details_dialog.dart';
import '../../shops/widgets/shop_thumbnail.dart';

class ShopApprovalRequestsCard extends StatelessWidget {
  final List<ShopModel> recentShops;

  const ShopApprovalRequestsCard({super.key, required this.recentShops});

  @override
  Widget build(BuildContext context) {
    final pendingShops =
        recentShops.where((shop) => shop.isPending).take(3).toList();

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
                Icons.verified_user_outlined,
                color: AppColors.neonGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Shop Approval Requests',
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
                onPressed: () => context.go('/shops'),
                child: const Text('View All →'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (pendingShops.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.neonGreen,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'All caught up!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'No pending shop approval requests.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            Column(
              children: pendingShops.map((shop) {
                return _ApprovalRequestRow(shop: shop);
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _ApprovalRequestRow extends StatelessWidget {
  final ShopModel shop;

  const _ApprovalRequestRow({required this.shop});

  Future<void> _approveShop(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Approve Shop',
        message: 'Approve "${shop.shopName}" so it can start selling on VEGHAM?',
        confirmLabel: 'Approve',
        confirmColor: AppColors.primaryGreen,
      ),
    );
    if (result != null && context.mounted) {
      context.read<ShopsBloc>().add(ShopApproved(shop.id));
    }
  }

  Future<void> _rejectShop(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Reject Shop',
        message: 'Provide a reason for rejecting "${shop.shopName}".',
        confirmLabel: 'Reject',
        confirmColor: AppColors.rejected,
        requireReason: true,
        reasonHint: 'Enter rejection reason...',
      ),
    );
    if (reason != null && reason.isNotEmpty && context.mounted) {
      context.read<ShopsBloc>().add(
        ShopRejected(shopId: shop.id, reason: reason),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ShopThumbnail(
            imageUrl: shop.shopImage,
            shopName: shop.shopName,
            size: 46,
            borderRadius: 10,
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (_) => ShopDetailsDialog(shop: shop),
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.shopName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.secondaryText,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        shop.locationLabel.isNotEmpty
                            ? shop.locationLabel
                            : shop.category,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Registered: ${shop.formattedCreatedAt}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Wrap(
            spacing: 6,
            children: [
              SizedBox(
                height: 30,
                child: ElevatedButton(
                  onPressed: () => _approveShop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonGreen,
                    foregroundColor: const Color(0xFF05130A),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Approve'),
                ),
              ),
              SizedBox(
                height: 30,
                child: OutlinedButton(
                  onPressed: () => _rejectShop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rejected,
                    backgroundColor: AppColors.rejected.withValues(alpha: 0.12),
                    side: BorderSide(
                      color: AppColors.rejected.withValues(alpha: 0.4),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Reject'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
