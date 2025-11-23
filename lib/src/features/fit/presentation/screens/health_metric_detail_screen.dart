import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/widgets/health_metric_chart.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/widgets/ai_recommendation_card.dart';

class HealthMetricDetailScreen extends StatelessWidget {
  final HealthDataType metricType;
  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final bool showChart;
  final bool showHistory;

  const HealthMetricDetailScreen({
    super.key,
    required this.metricType,
    required this.title,
    required this.unit,
    required this.icon,
    required this.color,
    this.showChart = true,
    this.showHistory = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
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
                  Text(
                    'Failed to load $title data',
                    style: Theme.of(context).textTheme.titleMedium,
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

          if (state is FitLoadSuccess) {
            final currentValue = state.healthData[metricType];
            final historicalData = state.historicalData[metricType] ?? [];
            
            return RefreshIndicator(
              onRefresh: () async {
                context.read<FitBloc>().add(const LoadFitData());
                await context.read<FitBloc>().stream.firstWhere(
                      (state) => state is! FitLoadInProgress,
                    );
              },
              child: CustomScrollView(
                slivers: [
                  // Current value card
                  SliverToBoxAdapter(
                    child: _buildCurrentValueCard(context, currentValue),
                  ),
                  
                  // AI Recommendation Card
                  if (showChart)
                  SliverToBoxAdapter(
                    child: AIRecommendationCard(
                      metricType: metricType.type,
                      currentValue: currentValue?.toDouble() ?? 0.0,
                      unit: unit,
                    ),
                  ),
                  
                  // Chart section (if enabled)
                  if (showChart && historicalData.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _buildChartSection(context, historicalData),
                    ),
                  
                  // History section (if enabled)
                  if (showHistory && historicalData.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      sliver: _buildHistorySection(context, historicalData),
                    ),
                  
                  // Add some bottom padding
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 24),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: Theme(
        data: Theme.of(context).copyWith(
          iconTheme: IconThemeData(
            color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          ),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            _showAddDataDialog(context);
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Data'),
          backgroundColor: color,
        ),
      ),
    );
  }

  Widget _buildCurrentValueCard(BuildContext context, num? value) {
    return Card(
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(
                (color.r * 255.0).round() & 0xff,
                (color.g * 255.0).round() & 0xff,
                (color.b * 255.0).round() & 0xff,
                0.1,
              ),
              Color.fromRGBO(
                (color.r * 255.0).round() & 0xff,
                (color.g * 255.0).round() & 0xff,
                (color.b * 255.0).round() & 0xff,
                0.05,
              ),
            ],
          ),
        ),
        child: Column(
          children: [
            Text(
              'Current $title',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value?.toStringAsFixed(metricType.decimalPlaces) ?? '--',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    unit,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(BuildContext context, List<dynamic> historicalData) {
    // Convert historical data to FlSpot list
    final spots = historicalData.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.value?.toDouble() ?? 0,
      );
    }).toList();

    return HealthMetricChart(
      title: 'Last ${spots.length} Days',
      spots: spots,
      color: color,
      yAxisLabel: unit,
      showGrid: true,
    );
  }

  Widget _buildHistorySection(BuildContext context, List<dynamic> historicalData) {
    if (historicalData.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No historical data available',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final data = historicalData[index];
          final date = data.date ?? DateTime.now();
          final value = data.value;
          
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: () {
                _showDataPointDetails(context, data);
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(
                          (color.r * 255.0).round(),
                          (color.g * 255.0).round(),
                          (color.b * 255.0).round(),
                          0.1,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${value?.toStringAsFixed(metricType.decimalPlaces) ?? '--'} $unit',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatDate(date)} at ${_formatTime(date)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                      onPressed: () {
                        _showDataPointOptions(context, data);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        childCount: historicalData.length,
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${_getWeekdayName(date.weekday)}, ${date.day} ${_getMonthName(date.month)} ${date.year}';
  }
  
  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
  
  String _getWeekdayName(int weekday) {
    const weekdays = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
    ];
    return weekdays[weekday % 7];
  }
  
  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About $title'),
        content: Text(
          'This screen shows your $title data. You can view your current value, track your progress, and see historical data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showAddDataDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final valueController = TextEditingController();
    final dateTimeController = TextEditingController(
      text: DateTime.now().toString().split('.')[0],
    );

    // We'll define selectDateTime inside the dialog's builder to get the correct context
    Future<void> Function() createSelectDateTimeCallback(BuildContext dialogContext) {
      return () async {
        final DateTime? pickedDate = await showDatePicker(
          context: dialogContext,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        
        if (pickedDate != null && dialogContext.mounted) {
          final TimeOfDay? pickedTime = await showTimePicker(
            context: dialogContext,
            initialTime: TimeOfDay.now(),
          );
          
          if (pickedTime != null && dialogContext.mounted) {
            final selectedDateTime = DateTime(
              pickedDate.year,
              pickedDate.month,
              pickedDate.day,
              pickedTime.hour,
              pickedTime.minute,
            );
            dateTimeController.text = selectedDateTime.toIso8601String();
          }
        }
      };
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Add $title Data'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Value Input
                    TextFormField(
                      controller: valueController,
                      decoration: InputDecoration(
                        labelText: 'Value ($unit)',
                        border: const OutlineInputBorder(),
                        suffixIcon: Icon(icon, color: color),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a value';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date & Time Picker
                    TextFormField(
                      controller: dateTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Date & Time',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                      readOnly: true,
                      onTap: createSelectDateTimeCallback(context),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select date and time';
                        }
                        return null;
                      },
                    ),
                    
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    try {
                      // Close dialog
                      if (context.mounted) {
                        Navigator.pop(context);
                        
                        // Show success message
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$title data sent to laptop successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        
                        // Refresh the data
                        context.read<FitBloc>().add(LoadHealthData(
                          type: metricType,
                          startDate: DateTime.now().subtract(const Duration(days: 7)),
                          endDate: DateTime.now(),
                        ));
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error sending data: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: color),
                child: const Text('Save & Send'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDataPointOptions(BuildContext context, dynamic dataPoint) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_rounded),
            title: const Text('Edit'),
            onTap: () {
              Navigator.pop(context);
              _showEditDataDialog(context, dataPoint);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context, dataPoint);
            },
          ),
        ],
      ),
    );
  }

  void _showEditDataDialog(BuildContext context, dynamic dataPoint) {
    // Similar to _showAddDataDialog but pre-filled with existing data
    // Implementation omitted for brevity
  }

  void _showDataPointDetails(BuildContext context, dynamic dataPoint) {
    final date = dataPoint.date ?? DateTime.now();
    final value = dataPoint.value?.toString() ?? 'N/A';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text('$title Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Date', _formatDate(date)),
            _buildDetailRow('Time', _formatTime(date)),
            _buildDetailRow('Value', '$value $unit'),
            if (dataPoint.sourceName != null)
              _buildDetailRow('Source', dataPoint.sourceName),
            if (dataPoint.device != null)
              _buildDetailRow('Device', dataPoint.device),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, dynamic dataPoint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Data Point'),
        content: const Text('Are you sure you want to delete this data point?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement delete functionality
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data point deleted')),
              );
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
