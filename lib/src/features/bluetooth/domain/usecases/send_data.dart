import 'package:dartz/dartz.dart';
import 'package:health_fit_tracker/src/core/error/failures.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/repositories/bluetooth_repository.dart';

/// Use case for sending data to a connected Bluetooth device.
class SendData {
  final BluetoothRepository repository;

  SendData(this.repository);

  /// Sends [data] to the connected Bluetooth device.
  /// 
  /// Returns [Right(unit)] if the data was sent successfully,
  /// or [Left(Failure)] if an error occurs.
  Future<Either<Failure, Unit>> call(List<int> data) async {
    try {
      await repository.sendData(data);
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
