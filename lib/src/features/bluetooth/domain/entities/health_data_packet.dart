class HealthDataPacket {
  final int timestamp;
  final int steps;
  final int heartRate;

  HealthDataPacket({
    required this.timestamp,
    required this.steps,
    required this.heartRate,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() => {
        'timestamp': timestamp,
        'steps': steps,
        'heart_rate': heartRate,
      };

  // Create from JSON
  factory HealthDataPacket.fromJson(Map<String, dynamic> json) {
    return HealthDataPacket(
      timestamp: json['timestamp'],
      steps: json['steps'],
      heartRate: json['heart_rate'],
    );
  }
}
