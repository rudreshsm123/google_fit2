import 'package:health/health.dart';

abstract class FitRemoteDataSource {
  // Authentication
  Future<bool> isConnected();
  Future<bool> hasPermissions();
  Future<bool> requestPermissions();
  Future<void> connect();
  Future<void> disconnect();
  
  // Health Data Getters
  Future<int> getStepCount({DateTime? start, DateTime? end});
  Future<int?> getHeartRate({DateTime? start, DateTime? end});
  
  // Background Sync
  Future<bool> setupBackgroundSync();
  Future<void> syncData();
  
  // Data Management
  Future<void> clearCache();
  
  // Health Data Types
  static final List<HealthDataType> dataTypes = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
  ];

  // Platform specific data types
  static const Map<HealthDataType, HealthDataType> platformDataTypes = {
    HealthDataType.STEPS: HealthDataType.STEPS,
    HealthDataType.HEART_RATE: HealthDataType.HEART_RATE,
  };
}
