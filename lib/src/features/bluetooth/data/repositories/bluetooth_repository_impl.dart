import 'package:health_fit_tracker/src/features/bluetooth/data/datasources/bluetooth_data_source.dart';
import 'package:health_fit_tracker/src/features/bluetooth/domain/repositories/bluetooth_repository.dart';
import 'package:health_fit_tracker/src/core/services/spp_bluetooth_service.dart';

class BluetoothRepositoryImpl implements BluetoothRepository {
  final BluetoothDataSource dataSource;

  BluetoothRepositoryImpl({required this.dataSource});

  @override
  Future<void> connectToDevice(String deviceId) async {
    await dataSource.connectToDevice(deviceId);
  }

  @override
  Future<void> disconnectDevice() async {
    await dataSource.disconnectDevice();
  }

  @override
  Future<void> sendData(List<int> data) async {
    await dataSource.sendData(data);
  }

  @override
  Stream<BluetoothConnectionState> get deviceConnectionState => dataSource.deviceConnectionState;

  @override
  Stream<List<int>> get dataStream => dataSource.dataStream;

  @override
  void dispose() {
    dataSource.dispose();
  }
}
