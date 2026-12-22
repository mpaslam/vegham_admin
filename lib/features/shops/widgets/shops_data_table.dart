import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/shop_status_badge.dart';
import '../models/shop_model.dart';
import 'shop_image_preview_dialog.dart';
import 'shop_thumbnail.dart';

class ShopsDataTable extends StatelessWidget {
  final List<ShopModel> shops;
  final String? loadingShopId;
  final ValueChanged<ShopModel> onViewDetails;
  final ValueChanged<ShopModel> onApprove;
  final ValueChanged<ShopModel> onReject;
  final ValueChanged<ShopModel> onToggleActive;

  const ShopsDataTable({
    super.key,
    required this.shops,
    this.loadingShopId,
    required this.onViewDetails,
    required this.onApprove,
    required this.onReject,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    if (shops.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.storefront_outlined,
                size: 40,
                color: AppColors.secondaryText,
              ),
              SizedBox(height: 12),
              Text(
                'No shops match your current filter.',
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
              columnSpacing: 16,
              horizontalMargin: 16,
              dataRowMinHeight: 62,
              dataRowMaxHeight: 74,
              columns: const [
                DataColumn(label: Text('Shop')),
                DataColumn(label: Text('Owner')),
                DataColumn(label: Text('Contact')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Location')),
                DataColumn(label: Text('Business Hours')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: shops.map((shop) {
                final isBusy = loadingShopId == shop.id;

                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShopThumbnail(
                            imageUrl: shop.shopImage,
                            shopName: shop.shopName,
                            size: 42,
                            borderRadius: 10,
                            onTap: () =>
                                ShopImagePreviewDialog.showForShop(context, shop),
                          ),
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Text(
                              shop.shopName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(shop.ownerName)),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shop.phone.isNotEmpty ? shop.phone : '—',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.primaryText,
                            ),
                          ),
                          if (shop.email.isNotEmpty)
                            Text(
                              shop.email,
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
                    DataCell(Text(shop.category)),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 170),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shop.deliveryZone.isNotEmpty
                                  ? shop.deliveryZone
                                  : shop.locationLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.primaryText,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (shop.address.isNotEmpty &&
                                shop.address != shop.deliveryZone)
                              Text(
                                shop.address,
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
                    ),
                    DataCell(
                      Text(
                        shop.businessHours?.summaryLabel ?? 'Not set',
                        style: TextStyle(
                          fontSize: 12,
                          color: shop.businessHours != null
                              ? AppColors.primaryText
                              : AppColors.secondaryText,
                        ),
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShopStatusBadge(status: shop.displayStatus),
                          if (shop.isApproved) ...[
                            const SizedBox(width: 6),
                            ShopStatusBadge(
                              status: shop.isActive ? 'Active' : 'Inactive',
                            ),
                          ],
                        ],
                      ),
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
                          : _actionRow(shop),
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
      children: shops.map((shop) {
        final isBusy = loadingShopId == shop.id;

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
                  ShopThumbnail(
                    imageUrl: shop.shopImage,
                    shopName: shop.shopName,
                    size: 48,
                    borderRadius: 10,
                    onTap: () =>
                        ShopImagePreviewDialog.showForShop(context, shop),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.shopName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${shop.ownerName} • ${shop.category}',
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ShopStatusBadge(status: shop.displayStatus),
                  if (shop.isApproved)
                    ShopStatusBadge(
                      status: shop.isActive ? 'Active' : 'Inactive',
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _mobileDetailRow(
                Icons.phone_outlined,
                shop.email.isNotEmpty
                    ? '${shop.phone} • ${shop.email}'
                    : shop.phone,
              ),
              const SizedBox(height: 4),
              _mobileDetailRow(
                Icons.location_on_outlined,
                shop.address.isNotEmpty && shop.address != shop.deliveryZone
                    ? '${shop.deliveryZone} (${shop.address})'
                    : shop.locationLabel,
              ),
              const SizedBox(height: 4),
              _mobileDetailRow(
                Icons.schedule_outlined,
                shop.businessHours?.summaryLabel ?? 'Hours not set',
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
                  children: [
                    OutlinedButton(
                      onPressed: loadingShopId != null
                          ? null
                          : () => onViewDetails(shop),
                      child: const Text('View'),
                    ),
                    if (shop.isPending) ...[
                      ElevatedButton(
                        onPressed: loadingShopId != null
                            ? null
                            : () => onApprove(shop),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.approved,
                        ),
                        child: const Text('Approve'),
                      ),
                      OutlinedButton(
                        onPressed: loadingShopId != null
                            ? null
                            : () => onReject(shop),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.rejected,
                        ),
                        child: const Text('Reject'),
                      ),
                    ],
                    if (shop.isApproved)
                      OutlinedButton(
                        onPressed: loadingShopId != null
                            ? null
                            : () => onToggleActive(shop),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: shop.isActive
                              ? AppColors.pending
                              : AppColors.approved,
                        ),
                        child: Text(shop.isActive ? 'Deactivate' : 'Activate'),
                      ),
                  ],
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _mobileDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.secondaryText),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text.isNotEmpty ? text : '—',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _actionRow(ShopModel shop) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: loadingShopId != null ? null : () => onViewDetails(shop),
          child: const Text('View'),
        ),
        if (shop.isPending) ...[
          TextButton(
            onPressed: loadingShopId != null ? null : () => onApprove(shop),
            style: TextButton.styleFrom(foregroundColor: AppColors.approved),
            child: const Text('Approve'),
          ),
          TextButton(
            onPressed: loadingShopId != null ? null : () => onReject(shop),
            style: TextButton.styleFrom(foregroundColor: AppColors.rejected),
            child: const Text('Reject'),
          ),
        ],
        if (shop.isApproved)
          TextButton(
            onPressed:
                loadingShopId != null ? null : () => onToggleActive(shop),
            style: TextButton.styleFrom(
              foregroundColor:
                  shop.isActive ? AppColors.pending : AppColors.approved,
            ),
            child: Text(shop.isActive ? 'Deactivate' : 'Activate'),
          ),
      ],
    );
  }
}
