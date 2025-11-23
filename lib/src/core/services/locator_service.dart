import 'dart:developer';

import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:health_fit_tracker/src/features/bluetooth/data/datasources/bluetooth_data_source.dart';
import 'package:health_fit_tracker/src/features/bluetooth/data/datasources/bluetooth_data_source_impl.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_local_data_source.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_local_data_source_impl.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_remote_data_source.dart';
import 'package:health_fit_tracker/src/features/fit/data/datasources/fit_remote_data_source_impl.dart';
import 'package:health_fit_tracker/src/features/fit/data/repositories/fit_repository_impl.dart';
import 'package:health_fit_tracker/src/features/fit/domain/repositories/fit_repository.dart';
import 'package:health_fit_tracker/src/features/fit/domain/usecases/get_heart_rate_data.dart';
import 'package:health_fit_tracker/src/features/fit/domain/usecases/get_step_count.dart';
import 'package:health_fit_tracker/src/features/fit/presentation/bloc/fit_bloc.dart';
import 'package:health_fit_tracker/src/features/bluetooth/data/repositories/bluetooth_repository_impl.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/repositories/bluetooth_repository.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/usecases/connect_to_device.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/usecases/send_data.dart';
import 'package:health_fit_tracker/src/features/bluetooth/presentation/bloc/bluetooth_bloc.dart';
import 'package:health_fit_tracker/src/core/config/google_fit_config.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  
  // Initialize Google Sign-In with required scopes and configuration
  final googleSignIn = GoogleSignIn(
    scopes: GoogleFitConfig.scopes,
    clientId: '342971306856-h3256at3qtsbj6nvit6oval0fnihknei.apps.googleusercontent.com',
    serverClientId: '342971306856-h3256at3qtsbj6nvit6oval0fnihknei.apps.googleusercontent.com',
  );
  
  // Try to sign in silently
  try {
    await googleSignIn.signInSilently();
    log('Silent sign-in successful');
  } catch (e) {
    log('Silent sign-in failed: $e');
    // This is normal if the user hasn't signed in before
  }
  
  // Set up authentication event listeners
  googleSignIn.userChanges.listen((user) {
    log('Google Sign-In user changed: ${user?.email ?? 'Signed out'}');
  });

  // Register external dependencies
  locator.registerLazySingleton(() => sharedPreferences);
  locator.registerLazySingleton(() => googleSignIn);

  // Data sources
  locator.registerLazySingleton<FitRemoteDataSource>(
    () => FitRemoteDataSourceImpl(
      googleSignIn: locator<GoogleSignIn>(),
      prefs: locator<SharedPreferences>(),
    ),
  );
  // Register local data source
  locator.registerFactory<FitLocalDataSource>(
    () => FitLocalDataSourceImpl(
      sharedPreferences: locator<SharedPreferences>(),
    ) as FitLocalDataSource,
  );
  locator.registerLazySingleton<BluetoothDataSource>(
    () => BluetoothDataSourceImpl(),
  );

  // Repositories
  locator.registerLazySingleton<FitRepository>(
    () => FitRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );
  locator.registerLazySingleton<BluetoothRepository>(
    () => BluetoothRepositoryImpl(
      dataSource: locator(),
    ),
  );

  // Use cases
  locator.registerLazySingleton(() => GetStepCount(locator()));
  locator.registerLazySingleton(() => GetHeartRateData(locator()));
  locator.registerLazySingleton(() => ConnectToDevice(locator()));
  locator.registerLazySingleton(() => SendData(locator()));

  // BLoCs
  locator.registerFactory(
    () => FitBloc(
      repository: locator(),
    ),
  );
  locator.registerFactory(
    () => BluetoothBloc(
      connectToDevice: locator(),
      sendData: locator(),
      bluetoothRepository: locator(),
    ),
  );
}
