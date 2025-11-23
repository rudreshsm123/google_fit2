
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/usecases/send_data.dart';
import 'package:health_fit_tracker/src/features/fit/domain/entities/health_data_type.dart';

// Callback type for receiving calculated calories
typedef OnCaloriesCalculated = void Function(double calories);

class BluetoothDataService {
  final SendData sendDataUseCase;
  Timer? _transmissionTimer;
  final int _transmissionInterval = 10; // Send data every 10 seconds
  OnCaloriesCalculated? onCaloriesCalculated;
  final List<int> _receivedData = [];

  BluetoothDataService({required this.sendDataUseCase});

  // Start periodic data transmission
  void startPeriodicTransmission(Map<HealthDataType, dynamic> healthData) {
    // Stop any existing transmission
    stopPeriodicTransmission();

    // Start new transmission timer
    _transmissionTimer = Timer.periodic(
      Duration(seconds: _transmissionInterval),
      (_) {
        // Fire and forget the async operation
        _sendHealthData(healthData).catchError((error) {
          debugPrint('Error in periodic health data transmission: $error');
        });
      },
    );

    // Send first data immediately
    _sendHealthData(healthData);
  }

  // Stop periodic data transmission
  void stopPeriodicTransmission() {
    _transmissionTimer?.cancel();
    _transmissionTimer = null;
  }

  // Handle incoming data from MATLAB
  void handleIncomingData(List<int> data) {
    _receivedData.addAll(data);
    
    // Look for STX and ETX markers
    final stxIndex = _receivedData.indexOf(0x02);
    final etxIndex = _receivedData.indexOf(0x03);
    
    if (stxIndex != -1 && etxIndex != -1 && stxIndex < etxIndex) {
      try {
        // Extract the JSON data between STX and ETX
        final jsonData = _receivedData.sublist(stxIndex + 1, etxIndex);
        final jsonString = utf8.decode(jsonData);
        final response = jsonDecode(jsonString);
        
        if (response is Map<String, dynamic> && response['type'] == 'calories') {
          final calories = (response['calories'] as num).toDouble();
          debugPrint('Received calories from MATLAB: $calories kcal');
          onCaloriesCalculated?.call(calories);
        }
        
        // Remove processed data from buffer
        _receivedData.removeRange(0, etxIndex + 1);
      } catch (e) {
        debugPrint('Error parsing MATLAB response: $e');
        _receivedData.clear();
      }
    } else if (_receivedData.length > 1000) {
      // Prevent buffer overflow
      _receivedData.clear();
    }
  }

  // Send health data to MATLAB
  Future<void> _sendHealthData(Map<HealthDataType, dynamic> healthData) async {
    try {
      // Extract step count and heart rate
      final stepCount = healthData[HealthDataType.steps] ?? 0;
      final heartRate = healthData[HealthDataType.heartRate] ?? 0;
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Create a data packet
      final dataPacket = {
        'type': 'health_data',
        'timestamp': timestamp,
        'steps': stepCount,
        'heart_rate': heartRate,
      };

      // Convert to JSON and then to bytes
      final jsonString = jsonEncode(dataPacket);
      final bytes = utf8.encode(jsonString);

      // Add start and end markers for MATLAB to parse
      final packet = <int>[];
      packet.add(0x02); // STX (start of text)
      packet.addAll(bytes);
      packet.add(0x03); // ETX (end of text)

      // Send data via Bluetooth
      await sendDataUseCase(packet);
      
      debugPrint('Sent data to MATLAB: $jsonString');
    } catch (e) {
      debugPrint('Error sending health data: $e');
      // You might want to implement reconnection logic here
    }
  }

  // Clean up resources
  void dispose() {
    stopPeriodicTransmission();
  }
}
