import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothUtils {
  // Scan for SPP (Serial Port Profile) devices
  static Stream<BluetoothDevice> scanForDevices() async* {
    // Check if Bluetooth is supported
    bool isSupported = await FlutterBluePlus.isSupported;
    if (!isSupported) {
      throw Exception('Bluetooth is not supported on this device');
    }

    // Request permissions
    await _requestPermissions();

    // Start scanning
    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 10),
      androidUsesFineLocation: true,
    );

    // Listen to scan results
    await for (List<ScanResult> results in FlutterBluePlus.scanResults) {
      for (var result in results) {
        final device = result.device;
        // Filter for devices with SPP service
        if (result.advertisementData.serviceUuids
            .any((uuid) => uuid.toString().toLowerCase().contains('1101'))) {
          yield device;
        }
      }
    }

    // Stop scanning when done
    await FlutterBluePlus.stopScan();
  }

  // Connect to the first available SPP device
  static Future<BluetoothDevice?> connectToFirstAvailableDevice() async {
    BluetoothDevice? foundDevice;
    try {
      // Start scanning
      final completer = Completer<BluetoothDevice>();
      final subscription = scanForDevices().listen(
        (device) {
          if (!completer.isCompleted) {
            foundDevice = device;
            completer.complete(device);
          }
        },
        onError: (e) => completer.completeError(
            Exception('Error scanning for devices: $e')),
        cancelOnError: true,
      );

      // Wait for first device or timeout
      await completer.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          subscription.cancel();
          throw TimeoutException('No Bluetooth devices found');
        },
      );
      
      // Stop scanning once we have a device
      await FlutterBluePlus.stopScan();
      return foundDevice;
    } catch (e) {
      await FlutterBluePlus.stopScan();
      rethrow;
    }
  }

  static Future<void> _requestPermissions() async {
    if (await Permission.bluetooth.request().isDenied) {
      await Permission.bluetooth.request();
    }
    if (await Permission.bluetoothScan.request().isDenied) {
      await Permission.bluetoothScan.request();
    }
    if (await Permission.bluetoothConnect.request().isDenied) {
      await Permission.bluetoothConnect.request();
    }
    if (await Permission.locationWhenInUse.request().isDenied) {
      await Permission.locationWhenInUse.request();
    }
  }
}
