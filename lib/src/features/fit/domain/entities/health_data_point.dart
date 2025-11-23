import 'package:equatable/equatable.dart';

class HealthDataPoint extends Equatable {
  final DateTime dateTime;
  final double value;
  final String? unit;
  final String? dataType;
  final String? deviceId;
  final String? deviceName;
  final Map<String, dynamic>? metadata;

  const HealthDataPoint({
    required this.dateTime,
    required this.value,
    this.unit,
    this.dataType,
    this.deviceId,
    this.deviceName,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        dateTime,
        value,
        unit,
        dataType,
        deviceId,
        deviceName,
        metadata,
      ];

  Map<String, dynamic> toJson() => {
        'dateTime': dateTime.toIso8601String(),
        'value': value,
        if (unit != null) 'unit': unit,
        if (dataType != null) 'dataType': dataType,
        if (deviceId != null) 'deviceId': deviceId,
        if (deviceName != null) 'deviceName': deviceName,
        if (metadata != null) 'metadata': metadata,
      };

  factory HealthDataPoint.fromJson(Map<String, dynamic> json) {
    return HealthDataPoint(
      dateTime: DateTime.parse(json['dateTime'] as String),
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String?,
      dataType: json['dataType'] as String?,
      deviceId: json['deviceId'] as String?,
      deviceName: json['deviceName'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
