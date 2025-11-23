import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<Either<Failure, DashboardStats>> getDashboardStats();
  
  // Add other methods for dashboard-related data fetching
  // Future<Either<Failure, List<Workout>>> getRecentWorkouts();
  // Future<Either<Failure, List<HealthMetric>>> getHealthMetrics();
}
