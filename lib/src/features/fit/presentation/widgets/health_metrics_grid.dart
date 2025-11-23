import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/heart_rate_detail_screen.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/steps_detail_screen.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/widgets/health_metric_card.dart';

class HealthMetricsGrid extends StatelessWidget {
  const HealthMetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FitBloc, FitState>(
      builder: (context, state) {
        final isLoading = state is FitLoadInProgress || state is FitInitial;
        final hasError = state is FitLoadFailure;
        final hasData = state is FitLoadSuccess;

        if (hasError) {
          return _buildErrorState(context, state);
        }

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          padding: const EdgeInsets.all(16),
          childAspectRatio: 1.5,
          children: [
            // Steps Card
            if (isLoading)
              const HealthMetricLoadingCard(
                title: 'Steps',
                icon: Icons.directions_walk_rounded,
                color: Color(0xFF6C5CE7),
              )
            else if (hasData)
              HealthMetricCard(
                title: 'Steps',
                value: state.healthData[HealthDataType.steps]?.toString() ?? '--',
                unit: 'steps',
                icon: Icons.directions_walk_rounded,
                color: const Color(0xFF6C5CE7),
                onTap: () {
                  Navigator.pushNamed(context, StepsDetailScreen.routeName);
                },
              ),

            // Heart Rate Card
            if (isLoading)
              const HealthMetricLoadingCard(
                title: 'Heart Rate',
                icon: Icons.favorite_rounded,
                color: Color(0xFFE84393),
              )
            else if (hasData)
              HealthMetricCard(
                title: 'Heart Rate',
                value: state.healthData[HealthDataType.heartRate]?.toString() ?? '--',
                unit: 'bpm',
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE84393),
                onTap: () {
                  Navigator.pushNamed(context, HeartRateDetailScreen.routeName);
                },
              ),

            // Calories Card (MATLAB-calculated)
            if (isLoading)
              const HealthMetricLoadingCard(
                title: 'Calories',
                icon: Icons.local_fire_department_rounded,
                color: Color(0xFFFF7675),
              )
            else if (hasData)
              HealthMetricCard(
                title: 'Calories',
                value: state.healthData[HealthDataType.calories]?.toStringAsFixed(0) ?? '--',
                unit: 'kcal',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFFF7675),
                onTap: () {
                  // Navigate to calories detail screen if needed
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, FitLoadFailure state) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load health data',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            state.error,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.read<FitBloc>().add(const LoadFitData());
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
