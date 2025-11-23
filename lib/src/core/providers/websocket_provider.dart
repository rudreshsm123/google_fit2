import 'package:flutter/foundation.dart';
import '../services/websocket_service.dart';

class WebSocketProvider with ChangeNotifier {
  final WebSocketService _webSocketService = WebSocketService();
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  // Check connection status
  void _checkConnection() {
    _isConnected = _webSocketService.isConnected;
    notifyListeners();
  }

  // Send data through WebSocket
  void sendData(dynamic data) {
    _webSocketService.sendData(data);
  }

  // Disconnect WebSocket
  void disconnect() {
    _webSocketService.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  // Reconnect WebSocket
  void reconnect() {
    _webSocketService.disconnect();
    // The WebSocketService will automatically attempt to reconnect
    // through its _reconnect() method when the connection is lost
    _checkConnection();
  }
}
