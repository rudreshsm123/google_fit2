part of 'bluetooth_bloc.dart';

abstract class BluetoothState extends Equatable {
  const BluetoothState();
  
  @override
  List<Object?> get props => [];
}

class BluetoothInitial extends BluetoothState {}

class BluetoothLoading extends BluetoothState {}

class BluetoothConnected extends BluetoothState {
  final String deviceName;
  
  const BluetoothConnected(this.deviceName);
  
  @override
  List<Object?> get props => [deviceName];
}

class BluetoothDisconnected extends BluetoothState {}

class BluetoothDataSent extends BluetoothState {
  final bool success;
  final String message;
  
  const BluetoothDataSent({
    required this.success,
    required this.message,
  });
  
  @override
  List<Object?> get props => [success, message];
}

class BluetoothError extends BluetoothState {
  final String message;
  
  const BluetoothError(this.message);
  
  @override
  List<Object?> get props => [message];
}
