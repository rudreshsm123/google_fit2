import 'package:equatable/equatable.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_point.dart';

import 'fit_bloc_base.dart';

// All event classes must extend FitEvent

// ===== Authentication Events =====
class CheckConnection extends FitEvent {
  const CheckConnection();
}

class RequestPermissions extends FitEvent {
  const RequestPermissions();
}

class ConnectToFit extends FitEvent {
  const ConnectToFit();
}

class DisconnectFromFit extends FitEvent {
  const DisconnectFromFit();
}

// ===== Data Loading Events =====
class LoadFitData extends FitEvent {
  final DateTime? startDate;
  final DateTime? endDate;
  
  const LoadFitData({this.startDate, this.endDate});
  
  @override
  List<Object> get props => [
        if (startDate != null) startDate!,
        if (endDate != null) endDate!,
      ];
}

class LoadHealthData extends FitEvent {
  final HealthDataType type;
  final DateTime? startDate;
  final DateTime? endDate;
  final Duration interval;
  
  const LoadHealthData({
    required this.type,
    this.startDate,
    this.endDate,
    this.interval = const Duration(days: 1),
  });
  
  @override
  List<Object> get props => [
        type,
        if (startDate != null) startDate!,
        if (endDate != null) endDate!,
        interval,
      ];
}

class LoadDailySummary extends FitEvent {
  final DateTime date;
  const LoadDailySummary(this.date);
  
  @override
  List<Object> get props => [date];
}

// ===== Data Management Events =====
class SyncData extends FitEvent {
  const SyncData();
}

class ClearCache extends FitEvent {
  const ClearCache();
}

// ===== Periodic Updates =====
class StartPeriodicUpdates extends FitEvent {
  final Duration interval;
  const StartPeriodicUpdates({this.interval = const Duration(minutes: 15)});
  
  @override
  List<Object> get props => [interval];
}

class StopPeriodicUpdates extends FitEvent {
  const StopPeriodicUpdates();
}

// ===== Specific Data Requests =====
class MeasureHeartRate extends FitEvent {
  const MeasureHeartRate();
}

class GetWeight extends FitEvent {
  const GetWeight();
}

class GetHeight extends FitEvent {
  const GetHeight();
}
