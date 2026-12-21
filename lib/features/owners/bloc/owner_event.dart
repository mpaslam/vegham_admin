import 'package:equatable/equatable.dart';

abstract class OwnerEvent extends Equatable {
  const OwnerEvent();

  @override
  List<Object?> get props => [];
}

class OwnersLoadRequested extends OwnerEvent {
  final String search;
  final String status;
  final int page;
  final int limit;

  const OwnersLoadRequested({
    this.search = '',
    this.status = 'All Owners',
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object?> get props => [search, status, page, limit];
}

class OwnerDetailsRequested extends OwnerEvent {
  final String ownerId;

  const OwnerDetailsRequested(this.ownerId);

  @override
  List<Object?> get props => [ownerId];
}

class OwnerStatusUpdateRequested extends OwnerEvent {
  final String ownerId;
  final bool isActive;

  const OwnerStatusUpdateRequested({
    required this.ownerId,
    required this.isActive,
  });

  @override
  List<Object?> get props => [ownerId, isActive];
}
