import '../../data/models/device_model.dart';
import '../../data/repositories/device_repository.dart';

class GetSensorDataUseCase {
  final DeviceRepository repository;

  GetSensorDataUseCase(this.repository);

  Future<List<DeviceModel>> execute() async {
    return await repository.getDevices();
  }
}
