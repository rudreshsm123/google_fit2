part of 'bluetooth_bloc.dart';

abstract class BluetoothEvent extends Equatable {
  const BluetoothEvent();
  
  @override
  List<Object?> get props => [];
}

class ConnectToDeviceEvent extends BluetoothEvent {
  final String deviceId;
  final String deviceName;
  
  const ConnectToDeviceEvent({
    required this.deviceId,
    required this.deviceName,
  });
  
  @override
  List<Object?> get props => [deviceId, deviceName];
}

class DisconnectDeviceEvent extends BluetoothEvent {}

class SendDataEvent extends BluetoothEvent {
  final String data;
  
  const SendDataEvent(this.data);
  
  @override
  List<Object?> get props => [data];
}

class BluetoothErrorEvent extends BluetoothEvent {
  final String message;
  
  const BluetoothErrorEvent(this.message);
  
  @override
  List<Object?> get props => [message];
}
