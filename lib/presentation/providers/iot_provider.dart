import 'package:flutter/material.dart';
import '../../data/models/device_model.dart';
import '../../data/repositories/device_repository.dart';
import '../../domain/usecases/get_sensor_data_usecase.dart';
import '../../data/services/mock_api_service.dart';

class IotProvider extends ChangeNotifier {
  List<DeviceModel> _devices = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isUsingCache = false;

  late final GetSensorDataUseCase _getSensorDataUseCase;

  List<DeviceModel> get devices => _devices;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isUsingCache => _isUsingCache;

  /// FIX 4: Getter untuk mengecek apakah ada error dan sedang menggunakan cache.
  /// Memindahkan logika kondisional dari UI build() ke provider layer.
  bool get hasErrorWithCache => _errorMessage.isNotEmpty && _isUsingCache;

  /// FIX 4: Getter untuk jumlah device yang aktif (status 'on').
  /// UI tidak perlu melakukan filtering/counting di dalam build().
  int get activeDeviceCount => _devices.where((d) => d.isOn).length;

  IotProvider() {
    // Ideally this should be injected via Dependency Injection (like get_it), 
    // but for simplicity in this refactor, we initialize it here.
    final repository = DeviceRepository();
    _getSensorDataUseCase = GetSensorDataUseCase(repository);
    fetchData(); 
  }

  Future<void> fetchData({bool isRefresh = false}) async {
    if (!isRefresh) {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();
    }

    try {
      final data = await _getSensorDataUseCase.execute();
      
      _devices = data;
      _isUsingCache = false;
      _errorMessage = '';
      
    } on CacheFallbackException catch (e) {
      _errorMessage = e.originalError;
      _devices = e.cachedData;
      _isUsingCache = true;
    } catch (e) {
      _errorMessage = e.toString();
      _devices = [];
      _isUsingCache = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleApiErrorSimulation(bool value) {
    MockApiService.simulateError = value;
    fetchData(); 
  }
}
