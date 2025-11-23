import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'fit_bloc_base.dart';

// Initial state
class FitInitial extends FitState {
  const FitInitial({
    super.isConnected = false,
    super.hasPermissions = false,
    super.lastSynced,
  });
  
  @override
  FitState copyWith({
    bool? isConnected,
    bool? hasPermissions,
    DateTime? lastSynced,
  }) {
    return FitInitial(
      isConnected: isConnected ?? this.isConnected,
      hasPermissions: hasPermissions ?? this.hasPermissions,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }
  
  @override
  List<Object?> get props => [isConnected, hasPermissions, lastSynced];
}

// Loading states
class FitLoadInProgress extends FitState {
  final String message;
  
  const FitLoadInProgress({
    this.message = 'Loading...',
    super.isConnected = false,
    super.hasPermissions = false,
    super.lastSynced,
  });
  
  @override
  List<Object?> get props => [...super.props, message];
  
  @override
  FitLoadInProgress copyWith({
    String? message,
    bool? isConnected,
    bool? hasPermissions,
    DateTime? lastSynced,
  }) {
    return FitLoadInProgress(
      message: message ?? this.message,
      isConnected: isConnected ?? this.isConnected,
      hasPermissions: hasPermissions ?? this.hasPermissions,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }
}

// Success state
class FitLoadSuccess extends FitState {
  final Map<HealthDataType, dynamic> healthData;
  final Map<HealthDataType, List<HealthDataPoint>> historicalData;
  final DateTime lastUpdated;
  final String? message;

  const FitLoadSuccess({
    required this.healthData,
    this.historicalData = const {},
    this.message,
    bool? isConnected,
    bool? hasPermissions,
    super.lastSynced,
    required this.lastUpdated,
  }) : super(
          isConnected: isConnected ?? true,
          hasPermissions: hasPermissions ?? true,
        );

  @override
  List<Object?> get props => [
        ...super.props,
        healthData,
        historicalData,
        lastUpdated,
        message,
      ];
  
  @override
  FitLoadSuccess copyWith({
    Map<HealthDataType, dynamic>? healthData,
    Map<HealthDataType, List<HealthDataPoint>>? historicalData,
    String? message,
    bool? isConnected,
    bool? hasPermissions,
    DateTime? lastSynced,
    DateTime? lastUpdated,
  }) {
    return FitLoadSuccess(
      healthData: healthData ?? this.healthData,
      historicalData: historicalData ?? this.historicalData,
      message: message ?? this.message,
      isConnected: isConnected ?? this.isConnected,
      hasPermissions: hasPermissions ?? this.hasPermissions,
      lastSynced: lastSynced ?? this.lastSynced,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  
  // Helper getters for step count and heart rate
  int get steps => healthData[HealthDataType.steps] as int? ?? 0;
  int? get heartRate => healthData[HealthDataType.heartRate] as int?;
  
  // Get historical data for a specific type
  List<HealthDataPoint> getHistoricalData(HealthDataType type) {
    return historicalData[type] ?? [];
  }
}

// Error state
class FitLoadFailure extends FitState {
  final String error;
  final StackTrace? stackTrace;
  final FitState? previousState;

  const FitLoadFailure({
    required this.error,
    this.stackTrace,
    this.previousState,
    bool? isConnected,
    bool? hasPermissions,
    super.lastSynced,
  }) : super(
          isConnected: isConnected ?? false,
          hasPermissions: hasPermissions ?? false,
        );
  
  @override
  List<Object?> get props => [
        ...super.props,
        error,
        stackTrace,
        previousState,
      ];
  
  @override
  FitLoadFailure copyWith({
    String? error,
    StackTrace? stackTrace,
    FitState? previousState,
    bool? isConnected,
    bool? hasPermissions,
    DateTime? lastSynced,
  }) {
    return FitLoadFailure(
      error: error ?? this.error,
      stackTrace: stackTrace ?? this.stackTrace,
      previousState: previousState ?? this.previousState,
      isConnected: isConnected ?? this.isConnected,
      hasPermissions: hasPermissions ?? this.hasPermissions,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }
}
