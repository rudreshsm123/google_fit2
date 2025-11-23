import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import 'package:health_fit_tracker/src/core/theme/app_theme.dart';
import 'package:health_fit_tracker/src/core/routing/app_router.dart';
import 'package:health_fit_tracker/src/features/auth/presentation/screens/splash_screen.dart';
import 'package:health_fit_tracker/src/core/services/locator_service.dart';
import 'package:health_fit_tracker/src/core/services/bluetooth_service.dart';

Future<void> main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  try {
    // Initialize service locator
    await setupLocator();
    
    // Initialize Bluetooth service
    try {
      await BluetoothService.initialize();
    } catch (e) {
      print('Bluetooth initialization error: $e');
      // Handle the error appropriately in your app
    }
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(
    MultiProvider(
      providers: [
        // Add your providers here
      ],
      child: const HealthFitTrackerApp(),
    ),
  );
}

class HealthFitTrackerApp extends StatelessWidget {
  const HealthFitTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health Fit Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: SplashScreen.routeName,
      onGenerateRoute: AppRouter.generateRoute,
      routes: AppRouter.routes,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaleFactor: 1.0, // Prevent system font size from affecting the app
          ),
          child: child!,
        );
      },
    );
  }
}
