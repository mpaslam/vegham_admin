import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/shop_status_badge.dart';
import '../models/shop_model.dart';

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
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.tableHeader),
              columnSpacing: 16,
              horizontalMargin: 16,
              columns: const [
                DataColumn(label: Text('Shop Name')),
                DataColumn(label: Text('Owner')),
                DataColumn(label: Text('Phone')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Location')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: shops.map((shop) {
                final isBusy = loadingShopId == shop.id;

                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        shop.shopName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(Text(shop.ownerName)),
                    DataCell(Text(shop.phone)),
                    DataCell(Text(shop.category)),
                    DataCell(Text(shop.locationLabel)),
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
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: loadingShopId != null
                                      ? null
                                      : () => onViewDetails(shop),
                                  child: const Text('View'),
                                ),
                                if (shop.isPending) ...[
                                  TextButton(
                                    onPressed: loadingShopId != null
                                        ? null
                                        : () => onApprove(shop),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.approved,
                                    ),
                                    child: const Text('Approve'),
                                  ),
                                  TextButton(
                                    onPressed: loadingShopId != null
                                        ? null
                                        : () => onReject(shop),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.rejected,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ],
                                if (shop.isApproved)
                                  TextButton(
                                    onPressed: loadingShopId != null
                                        ? null
                                        : () => onToggleActive(shop),
                                    style: TextButton.styleFrom(
                                      foregroundColor: shop.isActive
                                          ? AppColors.pending
                                          : AppColors.approved,
                                    ),
                                    child: Text(
                                      shop.isActive ? 'Deactivate' : 'Activate',
                                    ),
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
