import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';

class WeatherException implements Exception {
  WeatherException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => message;
}

class WeatherService {
  Future<WeatherModel> getCurrentWeatherByCity(String cityName) async {
    final data = await _get(
      Uri.parse(ApiConfig.currentWeatherUrl).replace(
        queryParameters: {
          'q': cityName,
          'appid': _apiKeyOrThrow(),
          'units': 'metric',
          'lang': 'vi',
        },
      ),
    );
    return WeatherModel.fromApiJson(data);
  }

  Future<WeatherModel> getCurrentWeatherByCoordinates(
    double lat,
    double lon,
  ) async {
    final data = await _get(
      Uri.parse(ApiConfig.currentWeatherUrl).replace(
        queryParameters: {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'appid': _apiKeyOrThrow(),
          'units': 'metric',
          'lang': 'vi',
        },
      ),
    );
    return WeatherModel.fromApiJson(data);
  }

  Future<List<ForecastModel>> getForecast(String cityName) async {
    final data = await _get(
      Uri.parse(ApiConfig.forecastUrl).replace(
        queryParameters: {
          'q': cityName,
          'appid': _apiKeyOrThrow(),
          'units': 'metric',
          'lang': 'vi',
        },
      ),
    );
    return _parseForecast(data);
  }

  Future<List<ForecastModel>> getForecastByCoordinates(
    double lat,
    double lon,
  ) async {
    final data = await _get(
      Uri.parse(ApiConfig.forecastUrl).replace(
        queryParameters: {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'appid': _apiKeyOrThrow(),
          'units': 'metric',
          'lang': 'vi',
        },
      ),
    );
    return _parseForecast(data);
  }

  static String getIconUrl(String iconCode) {
    return '${ApiConfig.iconBaseUrl}/$iconCode@2x.png';
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(response.body);
      final body = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

      if (response.statusCode == 200) {
        return body;
      }

      if (response.statusCode == 404) {
        throw WeatherException('Không tìm thấy thành phố', code: 404);
      }
      if (response.statusCode == 401) {
        throw WeatherException(
          'API key OpenWeatherMap chưa đúng hoặc chưa được cấu hình.',
          code: 401,
        );
      }

      throw WeatherException(
        (body['message'] ?? 'Không thể lấy dữ liệu thời tiết.').toString(),
        code: response.statusCode,
      );
    } on TimeoutException {
      throw WeatherException('Kết nối quá lâu, vui lòng thử lại.');
    } on SocketException {
      throw WeatherException('Không có kết nối mạng.');
    } on FormatException {
      throw WeatherException('Dữ liệu thời tiết không hợp lệ.');
    }
  }

  List<ForecastModel> _parseForecast(Map<String, dynamic> data) {
    final list = data['list'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ForecastModel.fromApiJson)
        .toList();
  }

  String _apiKeyOrThrow() {
    if (!ApiConfig.hasApiKey) {
      throw WeatherException(
        'Thiếu API key. Hãy tạo file .env từ .env.example và thêm OPENWEATHER_API_KEY.',
        code: 401,
      );
    }
    return ApiConfig.apiKey;
  }
}
