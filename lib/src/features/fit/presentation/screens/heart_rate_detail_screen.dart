import 'package:flutter/material.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/health_metric_detail_screen.dart';

class HeartRateDetailScreen extends StatelessWidget {
  static const routeName = '/heart-rate-detail';
  
  const HeartRateDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HealthMetricDetailScreen(
      metricType: HealthDataType.heartRate,
      title: 'Heart Rate',
      unit: 'bpm',
      icon: Icons.favorite,
      color: const Color(0xFFE84393),
      showChart: true,
      showHistory: true,
    );
  }
}
