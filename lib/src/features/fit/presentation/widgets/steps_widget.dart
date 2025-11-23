import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_fit_tracker/src/core/theme/app_theme.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:percent_indicator/percent_indicator.dart';

class StepsWidget extends StatelessWidget {
  const StepsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FitBloc, FitState>(
      builder: (context, state) {
        int stepCount = 0;
        
        // Safely handle different state types
        if (state is FitLoadSuccess) {
          final stepsData = state.healthData[HealthDataType.steps];
          stepCount = stepsData is int ? stepsData : 0;
        }
        
        final int goal = 10000; // Default step goal
        final double progress = stepCount / goal;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Steps',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        context.read<FitBloc>().add(const LoadFitData());
                      },
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: CircularPercentIndicator(
                    radius: 100.0,
                    lineWidth: 12.0,
                    percent: progress > 1.0 ? 1.0 : progress,
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stepCount.toString(),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'steps',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                    progressColor: AppTheme.primaryColor,
                    backgroundColor: Colors.grey.shade200,
                    circularStrokeCap: CircularStrokeCap.round,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('0'),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% of goal',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(goal.toString()),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress > 1.0 ? 1.0 : progress,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0 ? Colors.green : AppTheme.primaryColor,
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      // View step details
                    },
                    icon: const Icon(Icons.arrow_forward_ios, size: 14),
                    label: const Text('View Details'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
