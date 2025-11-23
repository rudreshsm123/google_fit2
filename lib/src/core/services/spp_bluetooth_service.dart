import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

// Custom enum to represent connection states
enum BluetoothConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error
}

class SppBluetoothService {
  static final SppBluetoothService _instance = SppBluetoothService._internal();
  final FlutterBluetoothSerial _bluetooth = FlutterBluetoothSerial.instance;
  BluetoothConnection? _connection;
  final StreamController<Uint8List> _dataController = StreamController<Uint8List>.broadcast();
  final StreamController<BluetoothConnectionState> _connectionStateController = 
      StreamController<BluetoothConnectionState>.broadcast();
  
  // Singleton pattern
  factory SppBluetoothService() {
    return _instance;
  }
  
  SppBluetoothService._internal();

  // Get stream of data received from the connected device
  Stream<Uint8List> get onDataReceived => _dataController.stream;

  // Check if Bluetooth is available
  Future<bool> get isAvailable async {
    return await _bluetooth.isAvailable ?? false;
  }

  // Check if Bluetooth is enabled
  Future<bool> get isEnabled async {
    return await _bluetooth.isEnabled ?? false;
  }

  // Request to enable Bluetooth
  Future<bool> requestEnable() async {
    return await _bluetooth.requestEnable() ?? false;
  }

  // Get list of paired devices
  Future<List<BluetoothDevice>> getPairedDevices() async {
    return await _bluetooth.getBondedDevices() ?? [];
  }

  // Get the connection state stream
  Stream<BluetoothConnectionState> get connectionState => _connectionStateController.stream;

  // Connect to a device
  Future<bool> connect(String address) async {
    try {
      _connectionStateController.add(BluetoothConnectionState.connecting);
      _connection = await BluetoothConnection.toAddress(address);
      _connectionStateController.add(BluetoothConnectionState.connected);
      
      // Listen for incoming data
      _connection!.input?.listen(
        (Uint8List data) {
          _dataController.add(data);
        },
        onDone: () {
          _connectionStateController.add(BluetoothConnectionState.disconnected);
          disconnect();
        },
        onError: (error) {
          _connectionStateController.add(BluetoothConnectionState.error);
          disconnect();
        },
      );
      
      return true;
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.error);
      print('Could not connect to the device: $e');
      return false;
    }
  }

  // Disconnect from the current device
  void disconnect() {
    try {
      if (_connection != null) {
        _connectionStateController.add(BluetoothConnectionState.disconnecting);
        _connection?.dispose();
        _connection = null;
        _connectionStateController.add(BluetoothConnectionState.disconnected);
      }
    } catch (e) {
      _connectionStateController.add(BluetoothConnectionState.error);
      print('Error during disconnect: $e');
    }
  }

  // Send data to the connected device
  void sendData(Uint8List data) {
    if (_connection?.isConnected ?? false) {
      _connection?.output.add(data);
    } else {
      throw Exception('Not connected to any device');
    }
  }

  // Check if connected to a device
  bool get isConnected => _connection?.isConnected ?? false;

  // Close all resources
  void dispose() {
    try {
      disconnect();
      _dataController.close();
      _connectionStateController.close();
    } catch (e) {
      print('Error during dispose: $e');
    }
  }
}
