import 'dart:async';
import 'package:health_fit_tracker/src/core/error/exceptions.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';
import 'package:health_fit_tracker/src/features/fit/domain/repositories/fit_repository.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_remote_data_source.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_local_data_source.dart';

class FitRepositoryImpl implements FitRepository {
  final FitRemoteDataSource remoteDataSource;
  final FitLocalDataSource localDataSource;
  
  // In-memory cache for storing health data
  final Map<String, dynamic> _cache = {};

  FitRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  // Authentication & Connection
  @override
  Future<bool> isConnected() => remoteDataSource.isConnected();

  @override
  Future<void> connect() => remoteDataSource.connect();

  @override
  Future<void> disconnect() => remoteDataSource.disconnect();

  @override
  Future<bool> hasPermissions() => remoteDataSource.hasPermissions();

  @override
  Future<bool> requestPermissions() => remoteDataSource.requestPermissions();

  // Health Data Getters
  @override
  Future<int> getStepCount({DateTime? start, DateTime? end}) async {
    try {
      final steps = await remoteDataSource.getStepCount(start: start, end: end);
      await localDataSource.saveStepCount(steps);
      return steps;
    } on ServerException {
      // Fallback to local data if available
      final localSteps = await localDataSource.getStepCount();
      if (localSteps != null) return localSteps;
      rethrow;
    }
  }

  @override
  Future<int?> getHeartRate({DateTime? start, DateTime? end}) async {
    try {
      final heartRate = await remoteDataSource.getHeartRate(start: start, end: end);
      if (heartRate != null) {
        await localDataSource.saveHeartRate(heartRate);
      }
      return heartRate;
    } on ServerException {
      // Fallback to local data if available
      return await localDataSource.getHeartRate();
    }
  }

  // Data Management
  @override
  Future<bool> isDataAvailable(HealthDataType type, {DateTime? start, DateTime? end}) async {
    try {
      final now = end ?? DateTime.now();
      final startDate = start ?? now.subtract(const Duration(days: 7));
      
      final data = await getHealthData(type, start: startDate, end: now);
      return data.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<HealthDataPoint>> getHealthData(
    HealthDataType type, {
    DateTime? start,
    DateTime? end,
    Duration interval = const Duration(days: 1),
  }) async {
    final cacheKey = '${type.type}_${start?.millisecondsSinceEpoch}_${end?.millisecondsSinceEpoch}';
    
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }
    
    try {
      // Handle different health data types
      dynamic value;
      if (type == HealthDataType.steps) {
        final steps = await remoteDataSource.getStepCount(start: start, end: end);
        value = HealthDataPoint(
          dateTime: end ?? DateTime.now(),
          value: steps.toDouble(),
          unit: 'count',
          dataType: type.type,
        );
} else if (type == HealthDataType.heartRate) {
        final heartRate = await remoteDataSource.getHeartRate(start: start, end: end);
        if (heartRate != null) {
          value = HealthDataPoint(
            dateTime: end ?? DateTime.now(),
            value: heartRate.toDouble(),
            unit: 'bpm',
            dataType: type.type,
          );
        }
      }
      
      final data = value != null ? [value as HealthDataPoint] : <HealthDataPoint>[];
      _cache[cacheKey] = data;
      return data;
    } on ServerException {
      // Fallback to local data if available
      return [];
    }
  }

  // Sync & Cache
  @override
  Future<bool> setupBackgroundSync() async {
    try {
      return await remoteDataSource.setupBackgroundSync();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> syncData() async {
    try {
      await remoteDataSource.syncData();
      await _clearCache();
    } catch (e) {
      throw ServerException('Failed to sync data: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    await _clearCache();
    await remoteDataSource.clearCache();
  }

  // Helper methods
  Future<void> _clearCache() async {
    _cache.clear();
  }
}
