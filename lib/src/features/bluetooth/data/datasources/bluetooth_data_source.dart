import 'dart:async';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:health_fit_tracker/src/core/services/spp_bluetooth_service.dart';

abstract class BluetoothDataSource {
  Future<void> connectToDevice(String deviceId);
  Future<void> disconnectDevice();
  Future<void> sendData(List<int> data);
  Stream<BluetoothConnectionState> get deviceConnectionState;
  Stream<List<int>> get dataStream;
  Future<List<BluetoothDevice>> getPairedDevices();
  void dispose();
}
