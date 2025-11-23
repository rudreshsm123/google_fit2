import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';

abstract class FitRepository {
  // Authentication & Connection
  Future<bool> isConnected();
  Future<bool> hasPermissions();
  Future<bool> requestPermissions();
  Future<void> connect();
  Future<void> disconnect();
  
  // Health Data Getters
  Future<int> getStepCount({DateTime? start, DateTime? end});
  Future<int?> getHeartRate({DateTime? start, DateTime? end});
  
  // Data Management
  Future<bool> isDataAvailable(HealthDataType type, {DateTime? start, DateTime? end});
  Future<List<HealthDataPoint>> getHealthData(
    HealthDataType type, {
    DateTime? start,
    DateTime? end,
    Duration interval = const Duration(days: 1),
  });
  
  // Sync & Cache
  Future<bool> setupBackgroundSync();
  Future<void> syncData();
  Future<void> clearCache();
  
  // Health Data Types
  static List<HealthDataType> get dataTypes => const [
        HealthDataType.steps,
        HealthDataType.heartRate,
      ];
}
