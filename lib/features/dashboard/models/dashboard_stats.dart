import 'package:equatable/equatable.dart';

import '../../products/models/product_model.dart';
import '../../shops/models/shop_model.dart';

class DashboardStats extends Equatable {
  final int totalShops;
  final int pendingShops;
  final int approvedShops;
  final int rejectedShops;
  final int activeShops;
  final int inactiveShops;
  final int totalProducts;
  final int availableProducts;
  final int unavailableProducts;
  final List<ShopModel> recentShops;
  final List<ProductModel> topProducts;

  const DashboardStats({
    required this.totalShops,
    required this.pendingShops,
    required this.approvedShops,
    required this.rejectedShops,
    required this.activeShops,
    required this.inactiveShops,
    required this.totalProducts,
    required this.availableProducts,
    required this.unavailableProducts,
    this.recentShops = const [],
    this.topProducts = const [],
  });

  factory DashboardStats.fromJson(
    Map<String, dynamic> json, {
    List<ShopModel> recentShops = const [],
    List<ProductModel> topProducts = const [],
  }) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : <String, dynamic>{};
    final shops = stats['shops'] is Map<String, dynamic>
        ? stats['shops'] as Map<String, dynamic>
        : <String, dynamic>{};
    final products = stats['products'] is Map<String, dynamic>
        ? stats['products'] as Map<String, dynamic>
        : <String, dynamic>{};

    return DashboardStats(
      totalShops: _toInt(shops['total']),
      pendingShops: _toInt(shops['pending']),
      approvedShops: _toInt(shops['approved']),
      rejectedShops: _toInt(shops['rejected']),
      activeShops: _toInt(shops['active']),
      inactiveShops: _toInt(shops['inactive']),
      totalProducts: _toInt(products['total']),
      availableProducts: _toInt(products['available']),
      unavailableProducts: _toInt(products['unavailable']),
      recentShops: recentShops,
      topProducts: topProducts,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  List<Object?> get props => [
    totalShops,
    pendingShops,
    approvedShops,
    rejectedShops,
    activeShops,
    inactiveShops,
    totalProducts,
    availableProducts,
    unavailableProducts,
    recentShops,
    topProducts,
  ];
}
