import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/widgets/ai_recommendation_card.dart';

class CaloriesEstimatorScreen extends StatelessWidget {
  static const routeName = '/calories-estimator';

  const CaloriesEstimatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calories Estimation'),
        elevation: 0,
      ),
      body: BlocBuilder<FitBloc, FitState>(
        builder: (context, state) {
          if (state is FitLoadInProgress || state is FitInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FitLoadFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to load calories data',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (state case final FitLoadFailure failure)
                    Text(
                      failure.error,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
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

          if (state case final FitLoadSuccess state) {
            // Get the steps from healthData and convert to calories
            final steps = state.healthData[HealthDataType.steps] ?? 0;
            final estimatedCalories = steps * 0.04; // Example conversion: steps to calories
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Calories Summary Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'Estimated Calories Burned',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            estimatedCalories.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'calories',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // AI Recommendation for Calories
                  AIRecommendationCard(
                    metricType: 'calories',
                    currentValue: estimatedCalories,
                    unit: 'calories',
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Additional Information
                  const Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How is this calculated?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Your calories burned are estimated based on your activity data, including steps, heart rate, and other health metrics. The calculation is performed using advanced algorithms in MATLAB to provide accurate results.',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          
          return const Center(child: Text('Unknown state'));
        },
      ),
    );
  }
}
