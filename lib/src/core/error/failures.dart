import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}

// General failures
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

// Bluetooth specific failures
class BluetoothFailure extends Failure {
  const BluetoothFailure(super.message);
}

class BluetoothNotSupportedFailure extends BluetoothFailure {
  const BluetoothNotSupportedFailure() : super('Bluetooth is not supported on this device');
}

class BluetoothNotEnabledFailure extends BluetoothFailure {
  const BluetoothNotEnabledFailure() : super('Bluetooth is not enabled');
}

class BluetoothPermissionDeniedFailure extends BluetoothFailure {
  const BluetoothPermissionDeniedFailure() : super('Bluetooth permission was denied');
}

class DeviceConnectionFailure extends BluetoothFailure {
  const DeviceConnectionFailure(String deviceId)
      : super('Failed to connect to device with ID: $deviceId');
}

class DeviceDisconnectedFailure extends BluetoothFailure {
  const DeviceDisconnectedFailure(String deviceId)
      : super('Device with ID $deviceId was disconnected');
}

class CharacteristicNotFoundFailure extends BluetoothFailure {
  const CharacteristicNotFoundFailure(String characteristicId)
      : super('Characteristic with ID $characteristicId not found');
}
