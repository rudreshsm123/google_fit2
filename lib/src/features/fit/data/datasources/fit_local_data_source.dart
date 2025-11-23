import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';

abstract class FitLocalDataSource {
  // Step count methods
  Future<int?> getStepCount();
  Future<void> saveStepCount(int steps);
  
  // Heart rate methods
  Future<int?> getHeartRate();
  Future<void> saveHeartRate(int heartRate);
  
  // Health data caching
  Future<void> cacheHealthData({
    required List<HealthDataPoint> dataPoints,
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  });
  
  Future<List<HealthDataPoint>?> getCachedHealthData({
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  });
  
  // Cache management
  Future<void> clearCachedData();
}
