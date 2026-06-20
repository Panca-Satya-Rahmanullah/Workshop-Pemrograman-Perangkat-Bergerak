import '../models/device_model.dart';
import '../services/mock_api_service.dart';
import '../services/local_storage_service.dart';

class DeviceRepository {
  Future<List<DeviceModel>> getDevices() async {
    try {
      // Fetch from API
      final apiData = await MockApiService.fetchDevices();
      
      // Save to cache
      await LocalStorageService.saveDevicesCache(apiData);
      
      return apiData;
    } catch (e) {
      // Fallback to cache if API fails
      final cachedData = await LocalStorageService.getDevicesCache();
      
      if (cachedData != null && cachedData.isNotEmpty) {
        // You might want to wrap this in a way that indicates it's cached data, 
        // but for now, we'll throw a specific exception or just return it. 
        // Returning it directly is simpler, but the UI needs to know it's cached.
        // For clean architecture, we can throw a custom exception that contains the cached data,
        // or return a Tuple/Result class. Let's use a custom exception to keep the signature simple,
        // or throw a specific error that the use case can catch.
        // Actually, it's better to just return the cached data and maybe let the UI check the timestamp,
        // OR we can throw a custom exception with the data. 
        // Let's create a custom exception in this file for simplicity.
        throw CacheFallbackException(cachedData, e.toString());
      } else {
        // No cache available, rethrow the original error
        throw Exception(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }
}

class CacheFallbackException implements Exception {
  final List<DeviceModel> cachedData;
  final String originalError;

  CacheFallbackException(this.cachedData, this.originalError);

  @override
  String toString() => "CacheFallbackException: $originalError";
}
