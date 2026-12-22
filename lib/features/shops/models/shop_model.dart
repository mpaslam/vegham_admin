import 'package:equatable/equatable.dart';

import 'business_hours_model.dart';

class ShopModel extends Equatable {
  final String id;
  final String shopName;
  final String ownerName;
  final String phone;
  final String email;
  final String category;
  final String address;
  final String deliveryZone;
  final String shopImage;
  final double? latitude;
  final double? longitude;
  final String status;
  final bool isActive;
  final String rejectionReason;
  final DateTime? createdAt;
  final BusinessHoursModel? businessHours;

  const ShopModel({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.category,
    required this.address,
    required this.deliveryZone,
    this.shopImage = '',
    this.latitude,
    this.longitude,
    required this.status,
    required this.isActive,
    this.rejectionReason = '',
    this.createdAt,
    this.businessHours,
  });

  String get normalizedStatus => status.toLowerCase();
  bool get isPending => normalizedStatus == 'pending';
  bool get isApproved => normalizedStatus == 'approved';
  bool get isRejected => normalizedStatus == 'rejected';

  String get displayStatus {
    switch (normalizedStatus) {
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  String get locationLabel => deliveryZone.isNotEmpty ? deliveryZone : address;

  String get formattedCreatedAt {
    final date = createdAt;
    if (date == null) return '—';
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
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    final ownerRaw = json['owner'];
    String resolvedOwnerName = (json['ownerName'] ?? '').toString();
    String resolvedEmail = (json['email'] ?? '').toString();

    if (ownerRaw is Map<String, dynamic>) {
      if (resolvedOwnerName.isEmpty) {
        resolvedOwnerName = (ownerRaw['name'] ?? '').toString();
      }
      if (resolvedEmail.isEmpty) {
        resolvedEmail = (ownerRaw['email'] ?? '').toString();
      }
    }

    final locationRaw = json['location'];
    double? lat;
    double? lng;
    if (locationRaw is Map<String, dynamic>) {
      final latVal = locationRaw['latitude'];
      final lngVal = locationRaw['longitude'];
      if (latVal is num) lat = latVal.toDouble();
      if (lngVal is num) lng = lngVal.toDouble();
    }

    DateTime? parsedCreatedAt;
    final createdRaw = json['createdAt'];
    if (createdRaw is String && createdRaw.isNotEmpty) {
      parsedCreatedAt = DateTime.tryParse(createdRaw);
    }

    return ShopModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      shopName: (json['shopName'] ?? '').toString(),
      ownerName: resolvedOwnerName,
      phone: (json['phone'] ?? '').toString(),
      email: resolvedEmail,
      category: (json['category'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      deliveryZone: (json['deliveryZone'] ?? '').toString(),
      shopImage: (json['shopImage'] ?? '').toString(),
      latitude: lat,
      longitude: lng,
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      rejectionReason: (json['rejectionReason'] ?? '').toString(),
      createdAt: parsedCreatedAt,
      businessHours: BusinessHoursModel.fromJsonNullable(json['businessHours']),
    );
  }

  ShopModel copyWith({
    String? id,
    String? shopName,
    String? ownerName,
    String? phone,
    String? email,
    String? category,
    String? address,
    String? deliveryZone,
    String? shopImage,
    double? latitude,
    double? longitude,
    String? status,
    bool? isActive,
    String? rejectionReason,
    DateTime? createdAt,
    BusinessHoursModel? businessHours,
  }) {
    return ShopModel(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      category: category ?? this.category,
      address: address ?? this.address,
      deliveryZone: deliveryZone ?? this.deliveryZone,
      shopImage: shopImage ?? this.shopImage,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      businessHours: businessHours ?? this.businessHours,
    );
  }

  @override
  List<Object?> get props => [
    id,
    shopName,
    ownerName,
    phone,
    email,
    category,
    address,
    deliveryZone,
    shopImage,
    latitude,
    longitude,
    status,
    isActive,
    rejectionReason,
    createdAt,
    businessHours,
  ];
}
