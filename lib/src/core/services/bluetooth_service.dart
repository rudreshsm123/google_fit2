import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothService {
  static Future<void> initialize() async {
    try {
      // Set log level (optional)
      FlutterBluePlus.setLogLevel(LogLevel.verbose, color: true);
      
      // Check if Bluetooth is supported on this device
      bool isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        throw Exception('Bluetooth is not supported on this device');
      }
      
      // Check if Bluetooth is on
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        // You might want to prompt the user to turn on Bluetooth
        throw Exception('Bluetooth is not turned on. Current state: ${adapterState.toString().split('.').last}');
      }
    } catch (e) {
      if (e.toString().contains('license')) {
        throw Exception('Bluetooth license error. Please provide a valid license key for FlutterBluePlus in the BluetoothService class.');
      }
      rethrow;
    }
  }
}
