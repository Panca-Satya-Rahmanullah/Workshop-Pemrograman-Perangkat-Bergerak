import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_model.dart';

class LocalStorageService {
  static const String _cacheKey = 'cached_devices';
  static const String _themeKey = 'is_dark_mode';

  static Future<void> saveDevicesCache(List<DeviceModel> devices) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = devices.map((d) => d.toJson()).toList();
    await prefs.setString(_cacheKey, jsonEncode(jsonList));
  }

  static Future<List<DeviceModel>?> getDevicesCache() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cachedData = prefs.getString(_cacheKey);
    
    if (cachedData != null) {
      List<dynamic> decodedData = jsonDecode(cachedData);
      return decodedData.map((data) => DeviceModel.fromJson(data)).toList();
    }
    return null;
  }

  static Future<void> saveThemeMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  static Future<bool> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }
}
