import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/usecases/get_dashboard_stats.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStats getDashboardStats;

  DashboardBloc({required this.getDashboardStats}) : super(DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    
    final result = await getDashboardStats();
    
    result.fold(
      (Failure failure) => emit(DashboardError(message: _mapFailureToMessage(failure))),
      (DashboardStats stats) => emit(DashboardLoaded(stats: stats)),
    );
  }
  
  String _mapFailureToMessage(Failure failure) {
    return 'Failed to load dashboard data';
  }
}
