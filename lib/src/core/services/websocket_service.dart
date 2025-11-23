import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  late WebSocketChannel _channel;
  bool _isConnected = false;
  final String _serverUrl = 'ws://YOUR_LAPTOP_IP:8080/ws'; // Replace with your laptop's IP

  // Private constructor
  WebSocketService._internal() {
    _initConnection();
  }

  // Factory constructor to return the same instance
  factory WebSocketService() {
    return _instance;
  }

  // Initialize WebSocket connection
  void _initConnection() {
    try {
      _channel = IOWebSocketChannel.connect(
        _serverUrl,
        headers: {'Connection': 'Upgrade', 'Upgrade': 'websocket'},
      );
      _isConnected = true;
      print('WebSocket connected to $_serverUrl');

      // Listen for messages
      _channel.stream.listen(
        (message) => _handleMessage(message),
        onError: (error) {
          print('WebSocket error: $error');
          _isConnected = false;
          _reconnect();
        },
        onDone: () {
          print('WebSocket connection closed');
          _isConnected = false;
          _reconnect();
        },
      );
    } catch (e) {
      print('Error connecting to WebSocket: $e');
      _isConnected = false;
      _reconnect();
    }
  }

  // Reconnect with exponential backoff
  void _reconnect() {
    if (_isConnected) return;
    
    int retryCount = 0;
    const maxRetries = 5;
    
    Future.delayed(Duration(seconds: 1 << retryCount)).then((_) {
      if (retryCount < maxRetries) {
        print('Attempting to reconnect (${retryCount + 1}/$maxRetries)...');
        _initConnection();
        retryCount++;
      } else {
        print('Max reconnection attempts reached');
      }
    });
  }

  // Handle incoming messages
  void _handleMessage(dynamic message) {
    print('Received: $message');
    // Here you can add your message handling logic
    // For example, you could use a StreamController to broadcast messages
  }

  // Send data to the server
  void sendData(dynamic data) {
    if (_isConnected) {
      try {
        _channel.sink.add(data);
      } catch (e) {
        print('Error sending data: $e');
        _isConnected = false;
        _reconnect();
      }
    } else {
      print('Cannot send data - not connected to WebSocket');
      _reconnect();
    }
  }

  // Close the WebSocket connection
  void disconnect() {
    _channel.sink.close();
    _isConnected = false;
    print('WebSocket disconnected');
  }

  // Check connection status
  bool get isConnected => _isConnected;
}
