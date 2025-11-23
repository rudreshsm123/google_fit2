import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int steps;
  final double distanceInKm;
  final int caloriesBurned;
  final int activeMinutes;
  final double? currentHeartRate;
  final DateTime lastUpdated;

  const DashboardStats({
    required this.steps,
    required this.distanceInKm,
    required this.caloriesBurned,
    required this.activeMinutes,
    this.currentHeartRate,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        steps,
        distanceInKm,
        caloriesBurned,
        activeMinutes,
        currentHeartRate,
        lastUpdated,
      ];

  DashboardStats copyWith({
    int? steps,
    double? distanceInKm,
    int? caloriesBurned,
    int? activeMinutes,
    double? currentHeartRate,
    DateTime? lastUpdated,
  }) {
    return DashboardStats(
      steps: steps ?? this.steps,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      currentHeartRate: currentHeartRate ?? this.currentHeartRate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
