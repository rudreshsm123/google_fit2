import 'package:flutter/material.dart';
import 'package:health/health.dart' as health_pkg;

class HealthDataType {
  final String type;
  final String displayName;
  final String unit;
  final IconData icon;
  final Color color;
  final int decimalPlaces;
  final double? goalValue;

  const HealthDataType._(
    this.type,
    this.displayName,
    this.unit,
    this.icon, {
    required this.color,
    this.decimalPlaces = 1,
    this.goalValue,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HealthDataType && other.type == type;
  }

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'HealthDataType($type)';

  // Mapping to health package's HealthDataType
  health_pkg.HealthDataType? toHealthPackageType() {
    switch (type) {
      case 'STEPS':
        return health_pkg.HealthDataType.STEPS;
      case 'HEART_RATE':
        return health_pkg.HealthDataType.HEART_RATE;
      default:
        return null;
    }
  }

  // Steps data type
  static const HealthDataType steps = HealthDataType._(
    'STEPS',
    'Steps',
    'steps',
    Icons.directions_walk,
    color: Color(0xFF6C5CE7),
  );

  // Heart rate data type
  static const HealthDataType heartRate = HealthDataType._(
    'HEART_RATE',
    'Heart Rate',
    'bpm',
    Icons.favorite,
    color: Color(0xFFE84393),
    goalValue: null, // No specific goal for heart rate
    decimalPlaces: 0,
  );

  // Calories data type (calculated by MATLAB)
  static const HealthDataType calories = HealthDataType._(
    'CALORIES',
    'Calories',
    'kcal',
    Icons.local_fire_department_rounded,
    color: Color(0xFFFF7675),
    decimalPlaces: 0,
  );

}
