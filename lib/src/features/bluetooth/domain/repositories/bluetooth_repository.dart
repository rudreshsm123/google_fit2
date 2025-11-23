import 'package:health_fit_tracker/src/core/services/spp_bluetooth_service.dart';

/// Abstract class defining the Bluetooth repository interface.
/// This defines the contract for Bluetooth operations in the application.
abstract class BluetoothRepository {
  /// Connects to a Bluetooth device with the given [deviceId].
  /// 
  /// Throws [Exception] if the connection fails.
  Future<void> connectToDevice(String deviceId);

  /// Disconnects from the currently connected Bluetooth device.
  Future<void> disconnectDevice();

  /// Sends [data] to the connected Bluetooth device.
  /// 
  /// Throws [Exception] if no device is connected.
  Future<void> sendData(List<int> data);

  /// Stream of the current device connection state.
  Stream<BluetoothConnectionState> get deviceConnectionState;

  /// Stream of data received from the connected Bluetooth device.
  Stream<List<int>> get dataStream;

  /// Releases all resources used by the repository.
  void dispose();
}
