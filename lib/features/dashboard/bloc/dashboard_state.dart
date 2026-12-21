import 'package:equatable/equatable.dart';

import '../models/dashboard_stats.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class DashboardFailure extends DashboardState {
  final String message;
  final bool isUnauthorized;

  const DashboardFailure(this.message, {this.isUnauthorized = false});

  @override
  List<Object?> get props => [message, isUnauthorized];
}
