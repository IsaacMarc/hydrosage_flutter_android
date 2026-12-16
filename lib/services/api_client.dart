import 'dart:io';
import 'package:dio/dio.dart';

/// REST Client communicating with the HydroSage FastAPI backend.
/// Automatically falls back when the local server is unreachable so the mobile app
/// stays functional in offline/field mode.
class HydroSageApiClient {
  String _baseUrl;
  late Dio _dio;

  HydroSageApiClient({String baseUrl = 'http://10.0.2.2:8000'}) : _baseUrl = baseUrl {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 3),
        receiveTimeout: const Duration(seconds: 6),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  String get baseUrl => _baseUrl;

  void updateBaseUrl(String newUrl) {
    final normalized = newUrl.trim().replaceAll(RegExp(r'/$'), '');
    if (normalized.isEmpty) return;
    _baseUrl = normalized;
    _dio.options.baseUrl = _baseUrl;
  }

  Future<Map<String, dynamic>?> fetchLatestTelemetry() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/telemetry/latest');
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (_) {}
    return null;
  }

  Future<List<dynamic>?> fetchCrops() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/crops');
      if (response.statusCode == 200) {
        return response.data?['crops'] as List<dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> fetchForecast(String cropId, {int currentDay = 18}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/forecast/$cropId',
        queryParameters: {'current_day': currentDay},
      );
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> triggerManualDose({
    required String pumpType,
    required double volumeMl,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/controls/manual-dose',
        data: {
          'pump_type': pumpType,
          'volume_ml': volumeMl,
        },
      );
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> runDiagnosticUpload({
    required File imageFile,
    required String cropId,
    required double ph,
    required double ec,
    required double tempC,
    required double humidityPct,
  }) async {
    try {
      final formData = FormData.fromMap({
        'crop_id': cropId,
        'ph': ph,
        'ec': ec,
        'temp_c': tempC,
        'humidity_pct': humidityPct,
        'file': await MultipartFile.fromFile(imageFile.path),
      });
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/diagnose',
        data: formData,
      );
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (_) {}
    return null;
  }
}
