import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/owner_model.dart';
import 'owner_status_badge.dart';

class OwnersTable extends StatelessWidget {
  final List<OwnerModel> owners;
  final String? loadingOwnerId;
  final ValueChanged<OwnerModel> onViewDetails;
  final ValueChanged<OwnerModel> onViewShop;
  final ValueChanged<OwnerModel> onToggleAccountStatus;

  const OwnersTable({
    super.key,
    required this.owners,
    this.loadingOwnerId,
    required this.onViewDetails,
    required this.onViewShop,
    required this.onToggleAccountStatus,
  });

  @override
  Widget build(BuildContext context) {
    if (owners.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 40,
                color: AppColors.secondaryText,
              ),
              SizedBox(height: 12),
              Text(
                'No owners match your search or filters.',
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
              columnSpacing: 18,
              horizontalMargin: 16,
              dataRowMinHeight: 60,
              dataRowMaxHeight: 70,
              columns: const [
                DataColumn(label: Text('Owner')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Phone')),
                DataColumn(label: Text('Shop Name')),
                DataColumn(label: Text('Shop Category')),
                DataColumn(label: Text('Shop Status')),
                DataColumn(label: Text('Account Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: owners.map((owner) {
                final isBusy = loadingOwnerId == owner.id;

                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.lightGreen,
                            child: Text(
                              owner.initials,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                owner.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              Text(
                                owner.id,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(owner.email)),
                    DataCell(Text(owner.phone)),
                    DataCell(
                      Text(
                        owner.shopName ?? 'No Shop',
                        style: TextStyle(
                          color: owner.hasShop
                              ? AppColors.primaryText
                              : AppColors.secondaryText,
                          fontWeight: owner.hasShop
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    DataCell(Text(owner.shopCategory ?? '—')),
                    DataCell(OwnerStatusBadge(status: owner.displayShopStatus)),
                    DataCell(
                      OwnerStatusBadge(
                        status: owner.isActive ? 'Active' : 'Inactive',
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
                                  onPressed: loadingOwnerId != null
                                      ? null
                                      : () => onViewDetails(owner),
                                  child: const Text('View Details'),
                                ),
                                TextButton(
                                  onPressed: loadingOwnerId != null
                                      ? null
                                      : () => onViewShop(owner),
                                  child: const Text('View Shop'),
                                ),
                                TextButton(
                                  onPressed: loadingOwnerId != null
                                      ? null
                                      : () => onToggleAccountStatus(owner),
                                  style: TextButton.styleFrom(
                                    foregroundColor: owner.isActive
                                        ? AppColors.rejected
                                        : AppColors.approved,
                                  ),
                                  child: Text(
                                    owner.isActive ? 'Deactivate' : 'Activate',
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
