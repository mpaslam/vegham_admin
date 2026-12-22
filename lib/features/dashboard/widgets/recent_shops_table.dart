import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shops/models/shop_model.dart';
import '../../shops/widgets/shop_details_dialog.dart';
import '../../shops/widgets/shop_image_preview_dialog.dart';
import '../../shops/widgets/shop_thumbnail.dart';
import 'shop_status_badge.dart';

class RecentShopsTable extends StatelessWidget {
  final List<ShopModel> shops;

  const RecentShopsTable({super.key, required this.shops});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Shops',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go('/shops'),
                icon: const Text('View All Shops'),
                label: const Icon(Icons.arrow_forward, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (shops.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No shops registered yet.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 680) {
                  return Column(
                    children: shops.map((shop) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            ShopThumbnail(
                              imageUrl: shop.shopImage,
                              shopName: shop.shopName,
                              size: 44,
                              borderRadius: 10,
                              onTap: () => ShopImagePreviewDialog.showForShop(
                                context,
                                shop,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shop.shopName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${shop.ownerName} • ${shop.locationLabel}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.secondaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  ShopStatusBadge(status: shop.displayStatus),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => ShopDetailsDialog(shop: shop),
                                );
                              },
                              child: const Text('View'),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        AppColors.tableHeader,
                      ),
                      columns: const [
                        DataColumn(label: Text('Shop Name')),
                        DataColumn(label: Text('Owner')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Location')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: shops.map((shop) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ShopThumbnail(
                                    imageUrl: shop.shopImage,
                                    shopName: shop.shopName,
                                    size: 36,
                                    borderRadius: 8,
                                    onTap: () =>
                                        ShopImagePreviewDialog.showForShop(
                                          context,
                                          shop,
                                        ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    shop.shopName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(shop.ownerName)),
                            DataCell(Text(shop.category)),
                            DataCell(Text(shop.locationLabel)),
                            DataCell(
                              ShopStatusBadge(status: shop.displayStatus),
                            ),
                            DataCell(
                              TextButton(
                                onPressed: () {
                                  showDialog<void>(
                                    context: context,
                                    builder: (_) =>
                                        ShopDetailsDialog(shop: shop),
                                  );
                                },
                                child: const Text('View'),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
