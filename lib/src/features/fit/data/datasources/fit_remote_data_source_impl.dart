import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:health/health.dart' as health_pkg;
import 'package:health_fit_tracker/src/core/error/exceptions.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart' as domain_entities;
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart' as domain;
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';

final _logger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 50,
    colors: true,
    printEmojis: true,
  ),
);

final health = health_pkg.Health();

class FitRemoteDataSourceImpl implements FitRemoteDataSource {
  // Implementation of FitRemoteDataSource interface
  static const String _lastSyncKey = 'last_sync_timestamp';
  static const Duration _cacheDuration = Duration(hours: 1);

  final GoogleSignIn _googleSignIn;
  final SharedPreferences _prefs;
  bool _isAuthorized = false;
  final Map<String, dynamic> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  DateTime? _lastSyncTime;
  GoogleSignInAccount? _currentUser;

  final _authStateController = StreamController<bool>.broadcast();
  Stream<bool> get authStateChanges => _authStateController.stream;
  StreamSubscription? _userChangesSubscription;

  FitRemoteDataSourceImpl({
    required GoogleSignIn googleSignIn,
    required SharedPreferences prefs,
  })  : _googleSignIn = googleSignIn,
        _prefs = prefs {
    _loadLastSyncTime();
    
    // Initialize current user
    _updateCurrentUser();
    
    // Set up user changes listener
    try {
      // Listen to auth state changes
      _userChangesSubscription = _googleSignIn.onCurrentUserChanged.listen((account) {
        _handleAuthChange(account);
      });
    } catch (e) {
      _logger.e('Error setting up auth listener: $e');
      // Fallback to checking current user
      _currentUser = _googleSignIn.currentUser;
      _handleAuthChange(_currentUser);
    }
  }
  
  Future<void> _updateCurrentUser() async {
    try {
      // First check the current user
      _currentUser = _googleSignIn.currentUser;
      _isAuthorized = _currentUser != null;
      
      // If no current user, try silent sign-in
      if (_currentUser == null) {
        try {
          _currentUser = await _signInSilently();
          _isAuthorized = _currentUser != null;
        } catch (e) {
          _logger.e('Silent sign-in failed: $e');
          _isAuthorized = false;
        }
      }
      
      _authStateController.add(_isAuthorized);
      
      if (_isAuthorized) {
        _logger.i('User authenticated: ${_currentUser!.email}');
      } else {
        _logger.i('No authenticated user found');
      }
    } catch (e) {
      _logger.e('Error updating current user: $e');
      _isAuthorized = false;
      _authStateController.add(false);
    }
  }

  @override
  Future<bool> isConnected() async {
    return _isAuthorized && _currentUser != null;
  }

  /// Initialize Google Sign-In
  /// Call this method when the app starts
  Future<void> initialize() async {
    try {
      // Try silent sign-in first to get current user
      _currentUser = await _signInSilently();
      
      // If still not signed in, the user needs to sign in manually
      if (_currentUser == null) {
        _logger.i('No active user session found');
      }

      // Update auth state
      _authStateController.add(_currentUser != null);

      // Listen for authentication events
      _googleSignIn.authenticationEvents.listen((event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          _handleAuthChange(event.user);
        } else if (event is GoogleSignInAuthenticationEventSignOut) {
          _handleAuthChange(null);
        }
      });

      _logger.i('Google Sign-In initialized');
    } catch (e) {
      _logger.e('Failed to initialize Google Sign-In: $e');
      rethrow;
    }
  }
  
  @override
  Future<void> connect() async {
    try {
      _currentUser = await _googleSignIn.signInSilently();
      if (_currentUser == null) {
        _currentUser = await _googleSignIn.signIn();
      }
      _isAuthorized = _currentUser != null;
      _authStateController.add(_isAuthorized);
      
      if (_isAuthorized) {
        await requestPermissions();
      }
      
      _logger.i('Successfully connected to Google Fit');
    } catch (e) {
      _logger.e('Error connecting to Google Fit: $e');
      _isAuthorized = false;
      _authStateController.add(false);
      throw ServerException('Failed to connect to Google Fit: $e');
    }
  }

  Future<GoogleSignInAccount?> _signInSilently() async {
    try {
      // Check if already signed in
      if (await _googleSignIn.isSignedIn()) {
        _currentUser = _googleSignIn.currentUser;
        _logger.i('User already signed in: ${_currentUser?.email}');
        return _currentUser;
      }
      return null;
    } catch (e) {
      _logger.w('Error checking sign-in status: $e');
      return null;
    }
  }

  void _handleAuthChange(GoogleSignInAccount? account) {
    _currentUser = account;
    _isAuthorized = account != null;
    _authStateController.add(_isAuthorized);
    
    if (account != null) {
      _logger.i('User signed in: ${account.email}');
      // Update last sync time when user signs in
      _updateLastSyncTime();
    } else {
      _logger.i('User signed out');
      // Clear cache when user signs out
      _clearCache();
    }
  }

  @override
  Future<bool> isConnected() async {
    try {
      if (_currentUser == null) {
        _currentUser = await _signInSilently();
      }
      _isAuthorized = _currentUser != null && await hasPermissions();
      return _isAuthorized;
    } catch (e) {
      _logger.e('Connection check failed: $e');
      return false;
    }
  }

  @override
  Future<bool> hasPermissions() async {
    try {
      // Check if we have the necessary permissions
      final types = [
        health_pkg.HealthDataType.STEPS,
        health_pkg.HealthDataType.HEART_RATE,
      ];

      final permissions = [
        health_pkg.HealthDataAccess.READ,
      ];

      final authorized = await health.requestAuthorization(types, permissions: permissions);
      return authorized;
    } catch (e) {
      print('❌ Error checking permissions: $e');
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      // Request the necessary permissions
      final types = [
        health_pkg.HealthDataType.STEPS,
        health_pkg.HealthDataType.HEART_RATE,
      ];

      final permissions = [
        health_pkg.HealthDataAccess.READ,
      ];

      // Request authorization
      final authorized = await health.requestAuthorization(types, permissions: permissions);

      if (authorized) {
        print('✅ Successfully requested health permissions');
      } else {
        print('⚠️ Failed to get required health permissions');
      }

      return authorized;
    } catch (e) {
      print('❌ Error requesting permissions: $e');
      return false;
    }
  }

  @override
  Future<void> connect() async {
    try {
      // Try silent sign-in first
      _currentUser = await _signInSilently();
      
      // If not signed in, show sign-in UI
      _currentUser ??= await _googleSignIn.signIn();
      
      if (_currentUser == null) {
        throw const ServerException('Sign in was cancelled by user');
      }

      // Request necessary permissions
      _isAuthorized = await hasPermissions() || await requestPermissions();
      
      if (!_isAuthorized) {
        throw const ServerException('Failed to get required permissions');
      }
      
      await _updateLastSyncTime();
      _logger.i('Successfully connected to Google Fit');
    } catch (e) {
      _logger.e('Failed to connect: $e');
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _googleSignIn.signOut();
      _currentUser = null;
      _isAuthorized = false;
      _authStateController.add(false);
      await _clearCache();
      _logger.i('Successfully disconnected from Google Fit');
    } catch (e) {
      _logger.e('Error disconnecting from Google Fit: $e');
      throw ServerException('Failed to disconnect from Google Fit');
    }
  }

  @override
  void dispose() {
    _userChangesSubscription?.cancel();
    _authStateController.close();
  }
  
  @override
  Future<bool> hasPermissions() async {
    try {
      if (!await isConnected()) {
        return false;
      }
      
      // Check each required data type
      for (final type in FitRemoteDataSource.dataTypes) {
        final hasAccess = await health.hasPermissions([type]).catchError((_) => false);
        if (!hasAccess) return false;
      }
      
      return true;
    } catch (e) {
      _logger.e('Error checking permissions: $e');
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      if (!await isConnected()) {
        await connect();
      }
      
      // Request permissions for all required data types
      final permissions = await health.requestAuthorization(
        FitRemoteDataSource.dataTypes,
      );
      
      _isAuthorized = permissions.every((p) => p == HealthAuthorizationStatus.AUTHORIZED);
      return _isAuthorized;
    } catch (e) {
      _logger.e('Error requesting permissions: $e');
      return false;
    }
  }

  @override
  Future<int> getStepCount({DateTime? start, DateTime? end}) async {
    final now = DateTime.now();
    final startDate = start ?? now.subtract(const Duration(days: 1));
    final endDate = end ?? now;
    
    try {
      final steps = await health.getHealthDataFromType(
        startDate,
        endDate,
        health_pkg.HealthDataType.STEPS,
      );
      
      return steps.fold<int>(0, (sum, data) => sum + (data.value as int? ?? 0));
    } catch (e) {
      _logger.e('Error getting step count: $e');
      throw ServerException('Failed to get step count');
    }
  }

  @override
  Future<int?> getHeartRate({DateTime? start, DateTime? end}) async {
    final now = DateTime.now();
    final startDate = start ?? now.subtract(const Duration(hours: 1));
    final endDate = end ?? now;
    
    try {
      final heartRateData = await health.getHealthDataFromType(
        startDate,
        endDate,
        health_pkg.HealthDataType.HEART_RATE,
      );
      
      if (heartRateData.isEmpty) return null;
      
      // Get the most recent heart rate reading
      heartRateData.sort((a, b) => b.dateTo.compareTo(a.dateTo));
      return heartRateData.first.value?.toInt();
    } catch (e) {
      _logger.e('Error getting heart rate: $e');
      throw ServerException('Failed to get heart rate');
    }
  }

  @override
  Future<bool> setupBackgroundSync() async {
    try {
      // Check if background data access is available
      final isAvailable = await health.prepareWriter();
      if (!isAvailable) {
        _logger.w('Background data access not available');
        return false;
      }
      
      // Register for background data updates
      // This is a simplified example - actual implementation would depend on your requirements
      health.configureListener(
        onData: (data) {
          _logger.i('Received health data update: $data');
          // Process the updated data as needed
        },
      );
      
      return true;
    } catch (e) {
      _logger.e('Error setting up background sync: $e');
      return false;
    }
  }

  @override
  Future<void> syncData() async {
    try {
      if (!await isConnected()) {
        await connect();
      }
      
      // Clear old cache before syncing new data
      await clearCache();
      
      // Sync steps
      await getStepCount();
      
      // Sync heart rate
      await getHeartRate();
      
      _logger.i('Data sync completed successfully');
    } catch (e) {
      _logger.e('Error syncing data: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _clearCache();
      _logger.i('Cache cleared successfully');
    } catch (e) {
      _logger.e('Error clearing cache: $e');
      throw ServerException('Failed to clear cache');
    }
  }

  Future<void> _updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    await _prefs.setInt(_lastSyncKey, _lastSyncTime!.millisecondsSinceEpoch);
  }

  Future<void> _loadLastSyncTime() async {
    final lastSyncMillis = await _prefs.getInt(_lastSyncKey);
    if (lastSyncMillis != null) {
      _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
    }
  }

  // Clear all cached data and reset timestamps
  Future<void> _clearCache() async {
    _cache.clear();
    _cacheTimestamps.clear();
    await _prefs.remove(_lastSyncKey);
    _lastSyncTime = null;
  }

  // Check if cache entry is still valid based on _cacheDuration
  bool _isCacheValid(String cacheKey) {
    if (!_cache.containsKey(cacheKey)) return false;

    final timestamp = _cacheTimestamps[cacheKey];
    if (timestamp == null) return false;

    final now = DateTime.now();
    final cacheAge = now.difference(timestamp);

    return cacheAge <= _cacheDuration;
  }

  // Update cache with a timestamp
  void _updateCache(String key, dynamic value) {
    _cache[key] = value;
    _cacheTimestamps[key] = DateTime.now();
  }

  Future<double> _getNumericValueFromHealthValue(dynamic value) async {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;

    // If it's a HealthValue, handle different subclasses
    if (value is health_pkg.HealthValue) {
      // For NumericHealthValue, use the numericValue property
      if (value is health_pkg.NumericHealthValue) {
        return value.numericValue.toDouble();
      }

      // For other HealthValue types, try to convert to string and parse
      final stringValue = value.toString();
      return double.tryParse(stringValue) ?? 0.0;
    }

    // For any other type, try to convert to string and parse
    return double.tryParse(value.toString()) ?? 0.0;
  }

  // Helper method to map custom HealthDataType to health_pkg.HealthDataType
  health_pkg.HealthDataType _mapToHealthPackageType(domain.HealthDataType type) {
    switch (type.type) {
      case 'STEPS':
        return health_pkg.HealthDataType.STEPS;
      case 'HEART_RATE':
        return health_pkg.HealthDataType.HEART_RATE;
      case 'WEIGHT':
        return health_pkg.HealthDataType.WEIGHT;
      case 'HEIGHT':
        return health_pkg.HealthDataType.HEIGHT;
      case 'ACTIVE_ENERGY_BURNED':
        return health_pkg.HealthDataType.ACTIVE_ENERGY_BURNED;
      case 'BLOOD_PRESSURE':
        return health_pkg.HealthDataType.BLOOD_PRESSURE_SYSTOLIC;
    // Add more cases as needed for other health data types
      default:
        throw UnsupportedError('Unsupported HealthDataType: ${type.type}');
    }
  }
}
