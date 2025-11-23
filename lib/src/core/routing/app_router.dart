import 'package:flutter/material.dart';
import 'package:health_fit_tracker/src/features/auth/presentation/screens/login_screen.dart';
import 'package:health_fit_tracker/src/features/auth/presentation/screens/register_screen.dart';
import 'package:health_fit_tracker/src/features/auth/presentation/screens/splash_screen.dart';
import 'package:health_fit_tracker/src/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/heart_rate_detail_screen.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/steps_detail_screen.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/screens/calories_estimator_screen.dart';
import 'package:health_fit_tracker/src/features/profile/presentation/screens/profile_screen.dart';
import 'package:health_fit_tracker/src/features/settings/presentation/screens/settings_screen_fixed.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth Routes
      case SplashScreen.routeName:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case LoginScreen.routeName:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case RegisterScreen.routeName:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
        
      // Main App Routes
      case DashboardScreen.routeName:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
        
      // Health Metric Detail Routes
      case StepsDetailScreen.routeName:
        return MaterialPageRoute(builder: (_) => const StepsDetailScreen());
      case HeartRateDetailScreen.routeName:
        return MaterialPageRoute(builder: (_) => const HeartRateDetailScreen());
      case CaloriesEstimatorScreen.routeName:
        return MaterialPageRoute(builder: (_) => const CaloriesEstimatorScreen());
        
      // Profile & Settings
      case ProfileScreen.routeName:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case SettingsScreen.routeName:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
        
      // Default/Error Route
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
  
  // Helper method to get route names
  static Map<String, WidgetBuilder> get routes => {
        SplashScreen.routeName: (context) => const SplashScreen(),
        LoginScreen.routeName: (context) => const LoginScreen(),
        RegisterScreen.routeName: (context) => const RegisterScreen(),
        DashboardScreen.routeName: (context) => const DashboardScreen(),
        StepsDetailScreen.routeName: (context) => const StepsDetailScreen(),
        HeartRateDetailScreen.routeName: (context) => const HeartRateDetailScreen(),
        ProfileScreen.routeName: (context) => const ProfileScreen(),
        SettingsScreen.routeName: (context) => const SettingsScreen(),
      };
}
