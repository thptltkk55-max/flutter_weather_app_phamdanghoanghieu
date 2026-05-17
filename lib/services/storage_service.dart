import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/forecast_model.dart';
import '../models/weather_model.dart';

class WeatherSettings {
  const WeatherSettings({
    this.temperatureUnit = 'celsius',
    this.use24Hour = true,
  });

  final String temperatureUnit;
  final bool use24Hour;

  bool get isFahrenheit => temperatureUnit == 'fahrenheit';

  WeatherSettings copyWith({
    String? temperatureUnit,
    bool? use24Hour,
  }) {
    return WeatherSettings(
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      use24Hour: use24Hour ?? this.use24Hour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperatureUnit': temperatureUnit,
      'use24Hour': use24Hour,
    };
  }

  factory WeatherSettings.fromJson(Map<String, dynamic> json) {
    return WeatherSettings(
      temperatureUnit: (json['temperatureUnit'] ?? 'celsius').toString(),
      use24Hour: json['use24Hour'] as bool? ?? true,
    );
  }
}

class StorageService {
  static const _weatherKey = 'cached_weather';
  static const _forecastKey = 'cached_forecast';
  static const _cacheTimeKey = 'cache_time';
  static const _favoriteCitiesKey = 'favorite_cities';
  static const _recentSearchesKey = 'recent_searches';
  static const _settingsKey = 'settings';

  Future<void> saveWeatherData(WeatherModel weather) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weatherKey, jsonEncode(weather.toJson()));
    await prefs.setString(_cacheTimeKey, DateTime.now().toIso8601String());
  }

  Future<WeatherModel?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_weatherKey);
    if (value == null) {
      return null;
    }
    return WeatherModel.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }

  Future<DateTime?> getCacheTime() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_cacheTimeKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<void> saveForecastData(List<ForecastModel> forecast) async {
    final prefs = await SharedPreferences.getInstance();
    final data = forecast.map((item) => item.toJson()).toList();
    await prefs.setString(_forecastKey, jsonEncode(data));
  }

  Future<List<ForecastModel>> getCachedForecast() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_forecastKey);
    if (value == null) {
      return [];
    }
    final data = jsonDecode(value) as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map(ForecastModel.fromJson)
        .toList();
  }

  Future<void> saveFavoriteCities(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteCitiesKey, cities.take(5).toList());
  }

  Future<List<String>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteCitiesKey) ?? [];
  }

  Future<void> saveRecentSearches(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentSearchesKey, cities.take(8).toList());
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentSearchesKey) ?? [];
  }

  Future<void> saveSettings(WeatherSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<WeatherSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_settingsKey);
    if (value == null) {
      return const WeatherSettings();
    }
    return WeatherSettings.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }
}
