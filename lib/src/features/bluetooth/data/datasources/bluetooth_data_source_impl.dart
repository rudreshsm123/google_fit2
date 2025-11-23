import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:health_fit_tracker/src/core/services/spp_bluetooth_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'bluetooth_data_source.dart';

class BluetoothDataSourceImpl implements BluetoothDataSource {
  final SppBluetoothService _bluetoothService = SppBluetoothService();
  final StreamController<List<int>> _dataController = StreamController<List<int>>.broadcast();
  
  @override
  Stream<List<int>> get dataStream => _dataController.stream;

  @override
  Future<void> connectToDevice(String deviceAddress) async {
    try {
      // Request necessary permissions
      await _requestPermissions();
      
      // Check if Bluetooth is available
      if (!(await _bluetoothService.isAvailable)) {
        throw Exception('Bluetooth is not available on this device');
      }
      
      // Check if Bluetooth is enabled
      if (!(await _bluetoothService.isEnabled)) {
        bool enabled = await _bluetoothService.requestEnable();
        if (!enabled) {
          throw Exception('Bluetooth needs to be enabled to connect to devices');
        }
      }
      
      // Connect to the device
      bool connected = await _bluetoothService.connect(deviceAddress);
      if (!connected) {
        throw Exception('Failed to connect to the device');
      }
      
      // Listen for incoming data
      _bluetoothService.onDataReceived.listen((data) {
        _dataController.add(data);
      });
      
    } catch (e) {
      await disconnectDevice();
      rethrow;
    }
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      await Permission.bluetooth.request();
      await Permission.bluetoothConnect.request();
      await Permission.bluetoothScan.request();
      await Permission.locationWhenInUse.request();
    }
  }

  @override
  Future<void> disconnectDevice() async {
    _bluetoothService.disconnect();
  }

  @override
  Future<void> sendData(List<int> data) async {
    try {
      _bluetoothService.sendData(Uint8List.fromList(data));
        await Future.delayed(const Duration(milliseconds: 20)); // Small delay between chunks
    } catch (e) {
      await disconnectDevice();
      rethrow;
    }
  }

  @override
  Stream<BluetoothConnectionState> get deviceConnectionState => _bluetoothService.connectionState;

  Stream<bool> get isConnectedStream => _bluetoothService.connectionState.map((state) => state == BluetoothConnectionState.connected);

  @override
  Future<List<BluetoothDevice>> getPairedDevices() async {
    try {
      // Check if Bluetooth is available and enabled
      if (!(await _bluetoothService.isAvailable) || 
          !(await _bluetoothService.isEnabled)) {
        return [];
      }
      
      return await _bluetoothService.getPairedDevices();
    } catch (e) {
      developer.log('Error getting paired devices', error: e, stackTrace: StackTrace.current);
      return [];
    }
  }

  @override
  Future<void> dispose() async {
    await disconnectDevice();
    await _dataController.close();
  }
}
