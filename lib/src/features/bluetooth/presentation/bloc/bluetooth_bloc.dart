import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/repositories/bluetooth_repository.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/usecases/connect_to_device.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/usecases/send_data.dart';

part 'bluetooth_event.dart';
part 'bluetooth_state.dart';

class BluetoothBloc extends Bloc<BluetoothEvent, BluetoothState> {
  final ConnectToDevice connectToDevice;
  final SendData sendData;
  final BluetoothRepository bluetoothRepository;

  BluetoothBloc({
    required this.connectToDevice,
    required this.sendData,
    required this.bluetoothRepository,
  }) : super(BluetoothInitial()) {
    on<ConnectToDeviceEvent>(_onConnectToDevice);
    on<DisconnectDeviceEvent>(_onDisconnectDevice);
    on<SendDataEvent>(_onSendData);
  }

  Future<void> _onConnectToDevice(
    ConnectToDeviceEvent event,
    Emitter<BluetoothState> emit,
  ) async {
    try {
      emit(BluetoothLoading());
      final result = await connectToDevice(event.deviceId);
      
      result.fold(
        (failure) => emit(BluetoothError(failure.toString())),
        (_) => emit(BluetoothConnected(event.deviceName)),
      );
    } catch (e) {
      emit(BluetoothError(e.toString()));
    }
  }

  Future<void> _onDisconnectDevice(
    DisconnectDeviceEvent event,
    Emitter<BluetoothState> emit,
  ) async {
    try {
      await bluetoothRepository.disconnectDevice();
      emit(BluetoothDisconnected());
    } catch (e) {
      emit(BluetoothError(e.toString()));
    }
  }

  Future<void> _onSendData(
    SendDataEvent event,
    Emitter<BluetoothState> emit,
  ) async {
    try {
      emit(BluetoothLoading());
      final dataBytes = utf8.encode(event.data);
      final result = await sendData(dataBytes);
      
      result.fold(
        (failure) => emit(BluetoothError(failure.toString())),
        (_) => emit(const BluetoothDataSent(
          success: true,
          message: 'Data sent successfully',
        )),
      );
    } catch (e) {
      emit(BluetoothError(e.toString()));
    }
  }
}
