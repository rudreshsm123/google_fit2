import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_fit_tracker/src/core/theme/app_theme.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class HeartRateWidget extends StatelessWidget {
  const HeartRateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FitBloc, FitState>(
      builder: (context, state) {
        if (state is FitLoadInProgress) {
          return _buildLoadingState();
        } else if (state is FitLoadFailure) {
          return _buildErrorState(state.error, context);
        } else if (state is! FitLoadSuccess) {
          return _buildInitialState(context);
        }

        // At this point, state is guaranteed to be FitLoadSuccess
        final int? heartRate = state.heartRate;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Heart Rate',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: SizedBox(
                    height: 200,
                    child: SfRadialGauge(
                      axes: <RadialAxis>[
                        RadialAxis(
                          minimum: 40,
                          maximum: 200,
                          showLabels: true,
                          showTicks: true,
                          radiusFactor: 0.9,
                          labelOffset: 8,
                          axisLineStyle: const AxisLineStyle(
                            thickness: 0.2,
                            thicknessUnit: GaugeSizeUnit.factor,
                            cornerStyle: CornerStyle.bothFlat,
                          ),
                          pointers: <GaugePointer>[
                            NeedlePointer(
                              value: heartRate?.toDouble() ?? 0,
                              needleStartWidth: 1,
                              needleEndWidth: 3,
                              needleLength: 0.7,
                              needleColor: AppTheme.primaryColor,
                              knobStyle: const KnobStyle(
                                knobRadius: 0.08,
                                sizeUnit: GaugeSizeUnit.factor,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                          annotations: <GaugeAnnotation>[
                            GaugeAnnotation(
                              positionFactor: 0.2,
                              angle: 90,
                              widget: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    heartRate?.toString() ?? '--',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'BPM',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          ranges: <GaugeRange>[
                            GaugeRange(
                              startValue: 40,
                              endValue: 60,
                              color: Colors.green,
                              startWidth: 0.2,
                              endWidth: 0.2,
                            ),
                            GaugeRange(
                              startValue: 60,
                              endValue: 100,
                              color: Colors.blue,
                              startWidth: 0.2,
                              endWidth: 0.2,
                            ),
                            GaugeRange(
                              startValue: 100,
                              endValue: 140,
                              color: Colors.orange,
                              startWidth: 0.2,
                              endWidth: 0.2,
                            ),
                            GaugeRange(
                              startValue: 140,
                              endValue: 200,
                              color: Colors.red,
                              startWidth: 0.2,
                              endWidth: 0.2,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildHeartRateRange(
                      'Resting',
                      '60-100',
                      Colors.blue,
                      heartRate != null && heartRate >= 60 && heartRate <= 100,
                    ),
                    _buildHeartRateRange(
                      'Moderate',
                      '100-140',
                      Colors.orange,
                      heartRate != null && heartRate > 100 && heartRate <= 140,
                    ),
                    _buildHeartRateRange(
                      'Intense',
                      '140+',
                      Colors.red,
                      heartRate != null && heartRate > 140,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      context.read<FitBloc>().add(const MeasureHeartRate());
                    },
                    icon: const Icon(Icons.favorite_border, size: 16),
                    label: const Text('Measure Now'),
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

  Widget _buildHeartRateRange(
    String label,
    String range,
    Color color,
    bool isActive,
  ) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: isActive ? color : color.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Colors.black87 : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          range,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? color : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Card(
      child: SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Measuring heart rate...'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // Retry measuring heart rate
                context.read<FitBloc>().add(const MeasureHeartRate());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Heart Rate',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Press the button below to measure your heart rate',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                BlocProvider.of<FitBloc>(context).add(const MeasureHeartRate());
              },
              icon: const Icon(Icons.favorite_border),
              label: const Text('Measure Heart Rate'),
            ),
          ],
        ),
      ),
    );
  }
}
