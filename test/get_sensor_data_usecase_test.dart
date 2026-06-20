import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:aplikasi_web_saya/data/models/device_model.dart';
import 'package:aplikasi_web_saya/data/repositories/device_repository.dart';
import 'package:aplikasi_web_saya/domain/usecases/get_sensor_data_usecase.dart';

// ============================================================================
// STEP 3: IMPLEMENT MOCKING
// Create a Mock class for DeviceRepository using Mockito.
// This ensures the unit tests do not depend on the real API or local storage.
// We override getDevices() with a noSuchMethod fallback to avoid Null type
// errors when the method has a non-nullable return type.
// ============================================================================
class MockDeviceRepository extends Mock implements DeviceRepository {
  @override
  Future<List<DeviceModel>> getDevices() =>
      super.noSuchMethod(
        Invocation.method(#getDevices, []),
        returnValue: Future<List<DeviceModel>>.value(<DeviceModel>[]),
        returnValueForMissingStub: Future<List<DeviceModel>>.value(<DeviceModel>[]),
      ) as Future<List<DeviceModel>>;
}

void main() {
  // Declare variables for the mock and use case
  late MockDeviceRepository mockRepository;
  late GetSensorDataUseCase useCase;

  // setUp runs before each test to provide a fresh mock and use case instance
  setUp(() {
    mockRepository = MockDeviceRepository();
    useCase = GetSensorDataUseCase(mockRepository);
  });

  // Helper: create a list of valid DeviceModel objects for testing
  List<DeviceModel> createMockDeviceList() {
    return [
      DeviceModel(
        deviceName: 'Living Room Sensor',
        temperature: 24.5,
        humidity: 60.0,
        status: 'on',
        updatedAt: DateTime.parse('2026-06-20T10:00:00.000'),
      ),
      DeviceModel(
        deviceName: 'Bedroom Sensor',
        temperature: 22.0,
        humidity: 55.0,
        status: 'off',
        updatedAt: DateTime.parse('2026-06-20T10:00:00.000'),
      ),
      DeviceModel(
        deviceName: 'Kitchen Sensor',
        temperature: 26.8,
        humidity: 65.0,
        status: 'on',
        updatedAt: DateTime.parse('2026-06-20T10:00:00.000'),
      ),
    ];
  }

  // ==========================================================================
  // STEP 4: UNIT TEST 1 — SUCCESS CASE
  // Verifies that GetSensorDataUseCase returns data successfully when the
  // MockRepository returns a valid list of sensor data.
  // ==========================================================================
  group('GetSensorDataUseCase', () {
    test('should return a list of sensor data when repository call is successful', () async {
      // Arrange: configure the mock to return a valid list of devices
      final mockDevices = createMockDeviceList();
      when(mockRepository.getDevices()).thenAnswer((_) async => mockDevices);

      // Act: execute the use case
      final result = await useCase.execute();

      // Assert: verify the result length and content
      expect(result, isA<List<DeviceModel>>());
      expect(result.length, 3);
      expect(result[0].deviceName, 'Living Room Sensor');
      expect(result[0].temperature, 24.5);
      expect(result[0].humidity, 60.0);
      expect(result[0].status, 'on');
      expect(result[1].deviceName, 'Bedroom Sensor');
      expect(result[2].deviceName, 'Kitchen Sensor');

      // Verify that repository.getDevices() was called exactly once
      verify(mockRepository.getDevices()).called(1);
    });

    // ========================================================================
    // STEP 5: UNIT TEST 2 — ERROR CASE
    // Verifies that GetSensorDataUseCase properly propagates exceptions when
    // the MockRepository throws an error (e.g., network failure).
    // ========================================================================
    test('should throw an exception when repository call fails', () async {
      // Arrange: configure the mock to throw an exception
      when(mockRepository.getDevices()).thenAnswer(
        (_) async => throw Exception('Gagal terhubung ke server API'),
      );

      // Act & Assert: verify that the use case throws the expected exception
      expect(
        () => useCase.execute(),
        throwsA(isA<Exception>()),
      );

      // Verify that repository.getDevices() was called exactly once
      verify(mockRepository.getDevices()).called(1);
    });

    // ========================================================================
    // STEP 6: UNIT TEST 3 — EDGE CASE (EMPTY RESPONSE)
    // Verifies that GetSensorDataUseCase handles an empty response correctly
    // when the MockRepository returns an empty list.
    // ========================================================================
    test('should return an empty list when repository returns no data', () async {
      // Arrange: configure the mock to return an empty list
      when(mockRepository.getDevices()).thenAnswer((_) async => []);

      // Act: execute the use case
      final result = await useCase.execute();

      // Assert: verify the result is empty
      expect(result, isA<List<DeviceModel>>());
      expect(result.isEmpty, true);
      expect(result.length, 0);

      // Verify that repository.getDevices() was called exactly once
      verify(mockRepository.getDevices()).called(1);
    });
  });
}
