import 'dart:convert';
import '../models/device_model.dart';

class MockApiService {
  static bool simulateError = false;

  static Future<List<DeviceModel>> fetchDevices() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (simulateError) {
      throw Exception("Gagal terhubung ke server API (Simulasi Error aktif)");
    }

    final String jsonResponse = '''
    [
      {
        "device_name": "Living Room Sensor",
        "temperature": 24.5,
        "humidity": 60.0,
        "status": "on",
        "updated_at": "${DateTime.now().toIso8601String()}"
      },
      {
        "device_name": "Bedroom Sensor",
        "temperature": 22.0,
        "humidity": 55.0,
        "status": "off",
        "updated_at": "${DateTime.now().toIso8601String()}"
      },
      {
        "device_name": "Kitchen Sensor",
        "temperature": 26.8,
        "humidity": 65.0,
        "status": "on",
        "updated_at": "${DateTime.now().toIso8601String()}"
      }
    ]
    ''';

    List<dynamic> decodedData = jsonDecode(jsonResponse);
    return decodedData.map((data) => DeviceModel.fromJson(data)).toList();
  }
}
