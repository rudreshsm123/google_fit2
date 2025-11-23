import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_local_data.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';

/// Implementation of [FitLocalDataSource] using SharedPreferences
class FitLocalDataSourceImpl implements FitLocalDataSource {
  final SharedPreferences _sharedPreferences;
  final Map<String, dynamic> _cache = {};

  FitLocalDataSourceImpl({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences;

  @override
  Future<void> cacheHealthData({
    required List<HealthDataPoint> dataPoints,
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final cacheKey = _generateCacheKey(dataType, startTime, endTime);
    _cache[cacheKey] = dataPoints;
    
    // Convert data points to JSON strings
    final dataStrings = dataPoints.map((point) => jsonEncode(point.toJson())).toList();
    
    // Save to SharedPreferences
    await _sharedPreferences.setStringList(cacheKey, dataStrings);
  }

  @override
  Future<List<HealthDataPoint>?> getCachedHealthData({
    required String dataType,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final cacheKey = _generateCacheKey(dataType, startTime, endTime);
    
    // Try to get from in-memory cache first
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey] as List<HealthDataPoint>?;
    }
    
    // If not in memory, try to load from SharedPreferences
    final cachedData = _sharedPreferences.getStringList(cacheKey);
    if (cachedData != null) {
      try {
        final dataPoints = cachedData
            .map((jsonStr) => HealthDataPoint.fromJson(jsonDecode(jsonStr)))
            .toList();
        _cache[cacheKey] = dataPoints;
        return dataPoints;
      } catch (e) {
        // If parsing fails, clear the invalid cache
        await _sharedPreferences.remove(cacheKey);
        return null;
      }
    }
    
    return null;
  }

  @override
  Future<void> saveStepCount(int steps) async {
    _cache['step_count'] = steps;
    await _sharedPreferences.setInt('step_count', steps);
  }

  @override
  Future<int?> getStepCount() async {
    if (_cache.containsKey('step_count')) {
      return _cache['step_count'] as int?;
    }
    return _sharedPreferences.getInt('step_count');
  }

  @override
  Future<int?> getHeartRate() async {
    if (_cache.containsKey('heart_rate')) {
      return _cache['heart_rate'] as int?;
    }
    return _sharedPreferences.getInt('heart_rate');
  }

  @override
  Future<void> saveHeartRate(int heartRate) async {
    _cache['heart_rate'] = heartRate;
    await _sharedPreferences.setInt('heart_rate', heartRate);
  }

  @override
  Future<void> clearCachedData() async {
    _cache.clear();
    // Clear all cached data from SharedPreferences
    await _sharedPreferences.clear();
  }

  // Helper method to generate a unique cache key
  String _generateCacheKey(String dataType, DateTime startTime, DateTime endTime) {
    return '${dataType}_${startTime.millisecondsSinceEpoch}_${endTime.millisecondsSinceEpoch}';
  }
}
