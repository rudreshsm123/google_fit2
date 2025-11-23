import 'package:dartz/dartz.dart';
import 'package:health_fit_tracker/src/core/error/failures.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/repositories/bluetooth_repository.dart';

/// Use case for connecting to a Bluetooth device.
/// 
/// This use case handles the business logic for connecting to a Bluetooth device
/// with the given [deviceId]. It returns either a [Failure] if the connection
/// fails, or [Unit] if the connection is successful.
class ConnectToDevice {
  final BluetoothRepository repository;

  ConnectToDevice(this.repository);

  /// Attempts to connect to a Bluetooth device with the given [deviceId].
  /// 
  /// Returns [Right(unit)] if the connection is successful,
  /// or [Left(Failure)] if an error occurs.
  Future<Either<Failure, Unit>> call(String deviceId) async {
    try {
      await repository.connectToDevice(deviceId);
      return const Right(unit);
    } catch (e) {
      return Left(BluetoothFailure(e.toString()));
    }
  }
}

/// Failure class for Bluetooth-related errors.
class BluetoothFailure extends Failure {
  const BluetoothFailure(super.message);

  @override
  List<Object> get props => [message];
}
