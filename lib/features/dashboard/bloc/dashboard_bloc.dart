import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../repository/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc({required this.repository}) : super(const DashboardInitial()) {
    on<DashboardStatsRequested>(_onStatsRequested);
    on<DashboardStatsRefreshed>(_onStatsRefreshed);
  }

  Future<void> _onStatsRequested(
    DashboardStatsRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await _fetchStats(emit);
  }

  Future<void> _onStatsRefreshed(
    DashboardStatsRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchStats(emit);
  }

  Future<void> _fetchStats(Emitter<DashboardState> emit) async {
    try {
      final stats = await repository.getDashboardStats();
      emit(DashboardLoaded(stats));
    } on ApiException catch (e) {
      emit(DashboardFailure(e.message, isUnauthorized: e.statusCode == 401));
    } catch (_) {
      emit(const DashboardFailure('Failed to load dashboard statistics.'));
    }
  }
}
