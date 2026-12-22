import 'package:equatable/equatable.dart';

import '../../products/models/product_model.dart';
import '../../shops/models/business_hours_model.dart';

class OwnersPageResult extends Equatable {
  final List<OwnerModel> owners;
  final PaginationInfo pagination;

  const OwnersPageResult({required this.owners, required this.pagination});

  @override
  List<Object?> get props => [owners, pagination];
}

class OwnerModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? shopId;
  final String? shopName;
  final String? shopCategory;
  final String shopStatus;
  final String? shopAddress;
  final String? deliveryZone;
  final String? shopImage;
  final BusinessHoursModel? businessHours;
  final bool isActive;
  final String registeredDate;
  final String lastUpdatedDate;

  const OwnerModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.shopId,
    this.shopName,
    this.shopCategory,
    required this.shopStatus,
    this.shopAddress,
    this.deliveryZone,
    this.shopImage,
    this.businessHours,
    required this.isActive,
    required this.registeredDate,
    required this.lastUpdatedDate,
  });

  bool get hasShop => shopName != null && shopStatus != 'No Shop';

  String get displayShopStatus {
    switch (shopStatus.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      case 'no shop':
        return 'No Shop';
      default:
        return shopStatus;
    }
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'O';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    final shopRaw = json['shop'];
    String? resolvedShopId;
    String? resolvedShopName;
    String? resolvedCategory;
    String resolvedShopStatus = 'No Shop';
    String? resolvedAddress;
    String? resolvedZone;
    String? resolvedShopImage;
    BusinessHoursModel? resolvedBusinessHours;
    String resolvedPhone = (json['phone'] ?? '').toString();

    if (shopRaw is Map<String, dynamic>) {
      resolvedShopId = (shopRaw['_id'] ?? shopRaw['id'])?.toString();
      resolvedShopName = shopRaw['shopName']?.toString();
      resolvedCategory = shopRaw['category']?.toString();
      resolvedAddress = shopRaw['address']?.toString();
      resolvedZone = shopRaw['deliveryZone']?.toString();
      resolvedShopImage = shopRaw['shopImage']?.toString();
      resolvedBusinessHours = BusinessHoursModel.fromJsonNullable(
        shopRaw['businessHours'],
      );
      final rawStatus = (shopRaw['status'] ?? '').toString().toLowerCase();
      switch (rawStatus) {
        case 'approved':
          resolvedShopStatus = 'Approved';
          break;
        case 'pending':
          resolvedShopStatus = 'Pending';
          break;
        case 'rejected':
          resolvedShopStatus = 'Rejected';
          break;
        default:
          resolvedShopStatus = rawStatus.isNotEmpty ? rawStatus : 'No Shop';
      }
      if (resolvedPhone.isEmpty) {
        resolvedPhone = (shopRaw['phone'] ?? '').toString();
      }
    }

    return OwnerModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: resolvedPhone.isNotEmpty ? resolvedPhone : '—',
      shopId: resolvedShopId,
      shopName: resolvedShopName,
      shopCategory: resolvedCategory,
      shopStatus: resolvedShopStatus,
      shopAddress: resolvedAddress,
      deliveryZone: resolvedZone,
      shopImage: resolvedShopImage,
      businessHours: resolvedBusinessHours,
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      registeredDate: _formatDate(json['createdAt']),
      lastUpdatedDate: _formatDate(json['updatedAt']),
    );
  }

  static String _formatDate(dynamic raw) {
    if (raw is! String || raw.isEmpty) return '—';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return '—';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = parsed.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  OwnerModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? shopId,
    String? shopName,
    String? shopCategory,
    String? shopStatus,
    String? shopAddress,
    String? deliveryZone,
    String? shopImage,
    BusinessHoursModel? businessHours,
    bool? isActive,
    String? registeredDate,
    String? lastUpdatedDate,
  }) {
    return OwnerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      shopCategory: shopCategory ?? this.shopCategory,
      shopStatus: shopStatus ?? this.shopStatus,
      shopAddress: shopAddress ?? this.shopAddress,
      deliveryZone: deliveryZone ?? this.deliveryZone,
      shopImage: shopImage ?? this.shopImage,
      businessHours: businessHours ?? this.businessHours,
      isActive: isActive ?? this.isActive,
      registeredDate: registeredDate ?? this.registeredDate,
      lastUpdatedDate: lastUpdatedDate ?? this.lastUpdatedDate,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    shopId,
    shopName,
    shopCategory,
    shopStatus,
    shopAddress,
    deliveryZone,
    shopImage,
    businessHours,
    isActive,
    registeredDate,
    lastUpdatedDate,
  ];
}
