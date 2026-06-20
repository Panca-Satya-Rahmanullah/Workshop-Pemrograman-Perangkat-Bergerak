class DeviceModel {
  final String deviceName;
  final double temperature;
  final double humidity;
  final String status;
  final DateTime updatedAt;

  DeviceModel({
    required this.deviceName,
    required this.temperature,
    required this.humidity,
    required this.status,
    required this.updatedAt,
  });

  /// FIX 4: Pre-computed getter untuk status perangkat.
  /// Menghindari komputasi `status.toLowerCase() == 'on'` berulang kali
  /// di dalam build() method setiap widget (DeviceCard, DetailScreen).
  bool get isOn => status.toLowerCase() == 'on';

  /// FIX 4: Pre-computed getter untuk format tanggal.
  /// Memindahkan logika formatting dari UI layer ke model layer
  /// sehingga build() method tidak melakukan string manipulation.
  String get formattedDate {
    return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year}, '
        '${updatedAt.hour.toString().padLeft(2, '0')}:'
        '${updatedAt.minute.toString().padLeft(2, '0')}';
  }

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      deviceName: json['device_name'] ?? 'Unknown Device',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'off',
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_name': deviceName,
      'temperature': temperature,
      'humidity': humidity,
      'status': status,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
