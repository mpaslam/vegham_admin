import 'package:equatable/equatable.dart';

class PaginationInfo extends Equatable {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  const PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    final total = _toInt(json['total']);
    final page = _toInt(json['page'], fallback: 1);
    final limit = _toInt(json['limit'], fallback: 10);
    final totalPages = _toInt(json['totalPages'], fallback: 1);

    return PaginationInfo(
      total: total,
      page: page,
      limit: limit,
      totalPages: totalPages,
      hasNextPage: json['hasNextPage'] is bool
          ? json['hasNextPage'] as bool
          : page < totalPages,
      hasPrevPage: json['hasPrevPage'] is bool
          ? json['hasPrevPage'] as bool
          : page > 1,
    );
  }

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  @override
  List<Object?> get props => [
    total,
    page,
    limit,
    totalPages,
    hasNextPage,
    hasPrevPage,
  ];
}

class ProductsPageResult extends Equatable {
  final List<ProductModel> products;
  final PaginationInfo pagination;

  const ProductsPageResult({required this.products, required this.pagination});

  @override
  List<Object?> get props => [products, pagination];
}

class ProductModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String? image;
  final String shopId;
  final String shopName;
  final String shopOwnerName;
  final String shopDeliveryZone;
  final String category;
  final double sellingPrice;
  final double? offerPrice;
  final String unit;
  final int quantity;
  final bool isAvailable;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    this.image,
    this.shopId = '',
    required this.shopName,
    this.shopOwnerName = '',
    this.shopDeliveryZone = '',
    required this.category,
    required this.sellingPrice,
    this.offerPrice,
    required this.unit,
    required this.quantity,
    required this.isAvailable,
    this.createdAt,
  });

  String get formattedSellingPrice => _formatPrice(sellingPrice);
  String get formattedOfferPrice =>
      offerPrice != null ? _formatPrice(offerPrice!) : '—';

  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return '₹${price.toInt()}';
    }
    return '₹${price.toStringAsFixed(2)}';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final shopRaw = json['shop'];
    String resolvedShopId = '';
    String resolvedShopName = 'Unknown Shop';
    String resolvedShopOwner = '';
    String resolvedZone = '';

    if (shopRaw is Map<String, dynamic>) {
      resolvedShopId = (shopRaw['_id'] ?? shopRaw['id'] ?? '').toString();
      resolvedShopName = (shopRaw['shopName'] ?? 'Unknown Shop').toString();
      resolvedShopOwner = (shopRaw['ownerName'] ?? '').toString();
      resolvedZone = (shopRaw['deliveryZone'] ?? '').toString();
    } else if (shopRaw is String) {
      resolvedShopId = shopRaw;
    }

    final offerRaw = json['offerPrice'];
    double? parsedOfferPrice;
    if (offerRaw is num) {
      parsedOfferPrice = offerRaw.toDouble();
    }

    DateTime? parsedCreatedAt;
    final createdRaw = json['createdAt'];
    if (createdRaw is String && createdRaw.isNotEmpty) {
      parsedCreatedAt = DateTime.tryParse(createdRaw);
    }

    final rawImage = json['image']?.toString().trim();
    final parsedImage = (rawImage != null && rawImage.isNotEmpty)
        ? rawImage
        : null;

    return ProductModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      image: parsedImage,
      shopId: resolvedShopId,
      shopName: resolvedShopName,
      shopOwnerName: resolvedShopOwner,
      shopDeliveryZone: resolvedZone,
      category: (json['category'] ?? '').toString(),
      sellingPrice: (json['sellingPrice'] is num)
          ? (json['sellingPrice'] as num).toDouble()
          : 0,
      offerPrice: parsedOfferPrice,
      unit: (json['unit'] ?? '').toString(),
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : 0,
      isAvailable: json['isAvailable'] is bool
          ? json['isAvailable'] as bool
          : true,
      createdAt: parsedCreatedAt,
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? image,
    String? shopId,
    String? shopName,
    String? shopOwnerName,
    String? shopDeliveryZone,
    String? category,
    double? sellingPrice,
    double? offerPrice,
    String? unit,
    int? quantity,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      shopOwnerName: shopOwnerName ?? this.shopOwnerName,
      shopDeliveryZone: shopDeliveryZone ?? this.shopDeliveryZone,
      category: category ?? this.category,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      offerPrice: offerPrice ?? this.offerPrice,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    image,
    shopId,
    shopName,
    shopOwnerName,
    shopDeliveryZone,
    category,
    sellingPrice,
    offerPrice,
    unit,
    quantity,
    isAvailable,
    createdAt,
  ];
}
