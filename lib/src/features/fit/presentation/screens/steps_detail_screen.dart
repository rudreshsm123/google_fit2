import 'package:flutter/material.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/health_metric_detail_screen.dart';

class StepsDetailScreen extends StatelessWidget {
  static const routeName = '/steps-detail';
  
  const StepsDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HealthMetricDetailScreen(
      metricType: HealthDataType.steps,
      title: 'Steps',
      unit: 'steps',
      icon: Icons.directions_walk_rounded,
      color: const Color(0xFF6C5CE7),
      showChart: true,
      showHistory: true,
    );
  }
}
