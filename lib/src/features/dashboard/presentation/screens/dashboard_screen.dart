import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_fit_tracker/src/core/theme/app_theme.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_event.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_state.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/widgets/health_metrics_grid.dart';

class DashboardScreen extends StatefulWidget {
  static const String routeName = '/dashboard';
  
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load initial data
    context.read<FitBloc>().add(const LoadFitData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // Navigate to settings
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Capture the context before async operations
          final bloc = context.read<FitBloc>();
          bloc.add(const LoadFitData());
          
          await Future.delayed(const Duration(seconds: 1));
          
          // Check if the widget is still mounted before using the context
          if (!mounted) return;
          
          await bloc.stream.firstWhere(
            (state) => state is! FitLoadInProgress,
          );
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Your existing content here
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Add your existing content here
                ],
              ),
            ),
            
            // Health metrics grid
            const SliverToBoxAdapter(
              child: HealthMetricsGrid(),
            ),
            
            // Add some bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Start a new activity
          _showNewActivityDialog(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Activity'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  void _showNewActivityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start New Activity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.directions_walk, color: AppTheme.primaryColor),
              title: const Text('Walking'),
              onTap: () {
                Navigator.pop(context);
                // Start walking activity
              },
            ),
            ListTile(
              leading: const Icon(Icons.directions_run, color: Colors.green),
              title: const Text('Running'),
              onTap: () {
                Navigator.pop(context);
                // Start running activity
              },
            ),
            ListTile(
              leading: const Icon(Icons.directions_bike, color: Colors.blue),
              title: const Text('Cycling'),
              onTap: () {
                Navigator.pop(context);
                // Start cycling activity
              },
            ),
            ListTile(
              leading: const Icon(Icons.fitness_center, color: Colors.orange),
              title: const Text('Workout'),
              onTap: () {
                Navigator.pop(context);
                // Start workout activity
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
