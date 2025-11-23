import 'package:dartz/dartz.dart';
import 'package:health_fit_tracker/src/core/error/failures.dart';
import 'package:health_fit_tracker/src/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:health_fit_tracker/src/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardStats {
  final DashboardRepository repository;

  GetDashboardStats(this.repository);

  Future<Either<Failure, DashboardStats>> call() async {
    return await repository.getDashboardStats();
  }
}
