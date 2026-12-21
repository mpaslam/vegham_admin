import 'package:equatable/equatable.dart';

abstract class ShopsEvent extends Equatable {
  const ShopsEvent();

  @override
  List<Object?> get props => [];
}

class ShopsRequested extends ShopsEvent {
  const ShopsRequested();
}

class ShopsRefreshed extends ShopsEvent {
  const ShopsRefreshed();
}

class ShopsFilterChanged extends ShopsEvent {
  final String status;

  const ShopsFilterChanged(this.status);

  @override
  List<Object?> get props => [status];
}

class ShopsSearchChanged extends ShopsEvent {
  final String query;

  const ShopsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class ShopApproved extends ShopsEvent {
  final String shopId;

  const ShopApproved(this.shopId);

  @override
  List<Object?> get props => [shopId];
}

class ShopRejected extends ShopsEvent {
  final String shopId;
  final String reason;

  const ShopRejected({required this.shopId, required this.reason});

  @override
  List<Object?> get props => [shopId, reason];
}

class ShopActiveStatusChanged extends ShopsEvent {
  final String shopId;
  final bool isActive;

  const ShopActiveStatusChanged({required this.shopId, required this.isActive});

  @override
  List<Object?> get props => [shopId, isActive];
}
