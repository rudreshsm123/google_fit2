import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';

/// Abstract class defining the local data source contract for health data
abstract class FitLocalDataSource {
  /// Saves health data points to local storage
  Future<void> cacheHealthData({
    required List<HealthDataPoint> dataPoints,
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  });

  /// Retrieves cached health data points
  Future<List<HealthDataPoint>?> getCachedHealthData({
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  });

  /// Clears all cached health data
  Future<void> clearCachedData();

  /// Saves the step count to local storage
  Future<void> saveStepCount(int steps);

  /// Retrieves the cached step count
  Future<int?> getStepCount();

  /// Saves the heart rate to local storage
  Future<void> saveHeartRate(int heartRate);

  /// Retrieves the cached heart rate
  Future<int?> getHeartRate();
}
