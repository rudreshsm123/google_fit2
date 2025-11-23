import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/domain/repositories/fit_repository.dart';

// Import the base classes
import 'fit_bloc_base.dart';

// Import the event classes
import 'fit_event.dart';

// Import the state classes
import 'fit_state.dart';

// Re-export all events
export 'fit_event.dart';

// Re-export the base classes
export 'fit_bloc_base.dart' show FitEvent, FitState;

class FitBloc extends Bloc<FitEvent, FitState> {
  final FitRepository repository;
  
  // Timer for periodic updates
  Timer? _updateTimer;
  
  // Cache for health data
  final Map<HealthDataType, dynamic> _healthDataCache = {};
  final Map<HealthDataType, List<HealthDataPoint>> _historicalDataCache = {};
  
  /// Creates a [FitBloc] with the provided [repository].
  /// The initial state is set to [FitInitial].
  FitBloc({
    required this.repository,
  }) : super(FitInitial() as FitState) {
    // Authentication events
    on<CheckConnection>(_onCheckConnection);
    on<RequestPermissions>(_onRequestPermissions);
    on<ConnectToFit>(_onConnectToFit);
    on<DisconnectFromFit>(_onDisconnectFromFit);
    
    // Data loading events
    on<LoadFitData>(_onLoadFitData);
    on<LoadHealthData>(_onLoadHealthData);
    
    // Data management events
    on<SyncData>(_onSyncData);
    on<ClearCache>(_onClearCache);
    
    // Periodic updates
    on<StartPeriodicUpdates>(_onStartPeriodicUpdates);
    on<StopPeriodicUpdates>(_onStopPeriodicUpdates);
    
    // Specific data requests
    on<MeasureHeartRate>(_onMeasureHeartRate);
  }

  // Authentication handlers
  Future<void> _onCheckConnection(
    CheckConnection event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(message: 'Connecting to Google Fit...'));
      await repository.connect();
      await _loadInitialData(emit);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  Future<void> _onRequestPermissions(
    RequestPermissions event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(message: 'Requesting permissions...'));
      final hasPermissions = await repository.requestPermissions();
      
      emit(state.copyWith(
        hasPermissions: hasPermissions,
      ));
      
      if (hasPermissions) {
        await _loadInitialData(emit);
      }
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  Future<void> _onConnectToFit(
    ConnectToFit event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(message: 'Connecting to Google Fit...') as FitState);
      await repository.connect();
      await _loadInitialData(emit);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  Future<void> _onDisconnectFromFit(
    DisconnectFromFit event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(
        message: 'Disconnecting...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      await repository.disconnect();
      emit(FitInitial(
        isConnected: false,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  // Data loading handlers
  Future<void> _onLoadFitData(
    LoadFitData event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(
        message: 'Loading fitness data...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      
      // Get step count
      final steps = await repository.getStepCount(
        start: startOfDay,
        end: now,
      );
      
      // Get heart rate
      final heartRate = await repository.getHeartRate(
        start: now.subtract(const Duration(hours: 1)),
        end: now,
      );
      
      // Update cache
      _healthDataCache[HealthDataType.steps] = steps;
      if (heartRate != null) {
        _healthDataCache[HealthDataType.heartRate] = heartRate;
      }
      
      emit(FitLoadSuccess(
        healthData: Map.from(_healthDataCache),
        historicalData: Map.from(_historicalDataCache),
        message: 'Data loaded successfully',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
        lastUpdated: DateTime.now(),
      ) as FitState);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  Future<void> _onLoadHealthData(
    LoadHealthData event,
    Emitter<FitState> emit,
  ) async {
    try {
      if (state is! FitLoadSuccess) {
        emit(FitLoadInProgress(
          message: 'Loading ${event.type} data...',
          isConnected: state.isConnected,
          hasPermissions: state.hasPermissions,
          lastSynced: state.lastSynced,
        ) as FitState);
      }
      
      final data = await repository.getHealthData(
        event.type,
        start: event.startDate,
        end: event.endDate,
        interval: event.interval,
      );
      
      _historicalDataCache[event.type] = data;
      
      if (state is FitLoadSuccess) {
        final currentState = state as FitLoadSuccess;
        emit(currentState.copyWith(
          historicalData: Map.from(_historicalDataCache),
          lastUpdated: DateTime.now(),
        ) as FitState);
      } else {
        emit(FitLoadSuccess(
          healthData: Map.from(_healthDataCache),
          historicalData: Map.from(_historicalDataCache),
          isConnected: state.isConnected,
          hasPermissions: state.hasPermissions,
          lastSynced: state.lastSynced,
          lastUpdated: DateTime.now(),
        ) as FitState);
      }
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  // Data management handlers
  Future<void> _onSyncData(
    SyncData event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(
        message: 'Syncing data...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      await repository.syncData();
      await _loadInitialData(emit);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  Future<void> _onClearCache(
    ClearCache event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(
        message: 'Clearing cache...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      await repository.clearCache();
      _healthDataCache.clear();
      _historicalDataCache.clear();
      
      emit(FitLoadSuccess(
        healthData: {},
        historicalData: {},
        message: 'Cache cleared',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
        lastUpdated: DateTime.now(),
      ) as FitState);
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  // Heart rate measurement handler
  Future<void> _onMeasureHeartRate(
    MeasureHeartRate event,
    Emitter<FitState> emit,
  ) async {
    try {
      emit(FitLoadInProgress(
        message: 'Measuring heart rate...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      
      final now = DateTime.now();
      final heartRate = await repository.getHeartRate(
        start: now.subtract(const Duration(minutes: 1)),
        end: now,
      );
      
      if (heartRate != null) {
        _healthDataCache[HealthDataType.heartRate] = heartRate;
        
        if (state is FitLoadSuccess) {
          final currentState = state as FitLoadSuccess;
          emit(currentState.copyWith(
            healthData: Map.from(_healthDataCache),
            historicalData: Map.from(_historicalDataCache),
            message: 'Heart rate measured: $heartRate bpm',
            isConnected: state.isConnected,
            hasPermissions: state.hasPermissions,
            lastSynced: state.lastSynced,
            lastUpdated: DateTime.now(),
          ) as FitState);
        } else {
          emit(FitLoadSuccess(
            healthData: Map.from(_healthDataCache),
            historicalData: Map.from(_historicalDataCache),
            message: 'Heart rate measured: $heartRate bpm',
            isConnected: state.isConnected,
            hasPermissions: state.hasPermissions,
            lastSynced: state.lastSynced,
            lastUpdated: DateTime.now(),
          ) as FitState);
        }
      } else {
        emit(FitLoadFailure(
          error: 'Failed to measure heart rate',
          isConnected: state.isConnected,
          hasPermissions: state.hasPermissions,
          lastSynced: state.lastSynced,
          previousState: state,
        ) as FitState);
      }
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  // Periodic updates
  void _onStartPeriodicUpdates(
    StartPeriodicUpdates event,
    Emitter<FitState> emit,
  ) {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(
      event.interval,
      (_) => add(LoadFitData()),
    );
  }
  
  void _onStopPeriodicUpdates(
    StopPeriodicUpdates event,
    Emitter<FitState> emit,
  ) {
    _updateTimer?.cancel();
    _updateTimer = null;
  }
  
  // Helper methods
  Future<void> _loadInitialData(Emitter<FitState> emit) async {
    try {
      emit(FitLoadInProgress(
        message: 'Loading initial data...',
        isConnected: state.isConnected,
        hasPermissions: state.hasPermissions,
        lastSynced: state.lastSynced,
      ) as FitState);
      
      // Load steps and heart rate data
      await _onLoadFitData(LoadFitData(), emit);
      
      // Load historical data for the current day
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      
      await _onLoadHealthData(
        LoadHealthData(
          type: HealthDataType.steps,
          startDate: startOfDay,
          endDate: now,
          interval: const Duration(hours: 1),
        ),
        emit,
      );
      
      await _onLoadHealthData(
        LoadHealthData(
          type: HealthDataType.heartRate,
          startDate: now.subtract(const Duration(hours: 1)),
          endDate: now,
          interval: const Duration(minutes: 5),
        ),
        emit,
      );
    } catch (e, stackTrace) {
      _handleError(emit, e, stackTrace);
    }
  }
  
  void _handleError(Emitter<FitState> emit, dynamic error, StackTrace stackTrace) {
    log('Error in FitBloc', error: error, stackTrace: stackTrace);
    
    String errorMessage = 'An error occurred';
    if (error is String) {
      errorMessage = error;
    } else if (error is Exception) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    }
    
    emit(FitLoadFailure(
      error: errorMessage,
      stackTrace: stackTrace,
      previousState: state,
      isConnected: state.isConnected,
      hasPermissions: state.hasPermissions,
      lastSynced: state.lastSynced,
    ) as FitState);
  }

  @override
  Future<void> close() {
    _updateTimer?.cancel();
    return super.close();
  }
}
