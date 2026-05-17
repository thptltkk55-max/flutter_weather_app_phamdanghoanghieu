import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static const String currentWeatherUrl =
      'https://api.openweathermap.org/data/2.5/weather';
  static const String forecastUrl =
      'https://api.openweathermap.org/data/2.5/forecast';
  static const String iconBaseUrl = 'https://openweathermap.org/img/wn';

  static String get apiKey => dotenv.env['OPENWEATHER_API_KEY']?.trim() ?? '';
  static bool get hasApiKey => apiKey.isNotEmpty;
}
