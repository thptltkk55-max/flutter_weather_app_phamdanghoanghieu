import 'package:flutter/foundation.dart';

import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../services/connectivity_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

enum WeatherState { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    WeatherService? weatherService,
    LocationService? locationService,
    StorageService? storageService,
    ConnectivityService? connectivityService,
  })  : _weatherService = weatherService ?? WeatherService(),
        _locationService = locationService ?? LocationService(),
        _storageService = storageService ?? StorageService(),
        _connectivityService = connectivityService ?? ConnectivityService();

  final WeatherService _weatherService;
  final LocationService _locationService;
  final StorageService _storageService;
  final ConnectivityService _connectivityService;

  WeatherModel? currentWeather;
  List<ForecastModel> forecast = [];
  WeatherState state = WeatherState.initial;
  String? errorMessage;
  bool isUsingCachedData = false;
  DateTime? cacheTime;
  WeatherSettings settings = const WeatherSettings();
  List<String> favoriteCities = [];
  List<String> recentSearches = [];

  String? _lastCity;
  bool _lastQueryWasLocation = false;

  Future<void> initialize() async {
    settings = await _storageService.getSettings();
    favoriteCities = await _storageService.getFavoriteCities();
    recentSearches = await _storageService.getRecentSearches();
    await loadCachedWeather(silent: true);
    notifyListeners();
  }

  Future<void> fetchWeatherByCity(String cityName) async {
    final query = cityName.trim();
    if (query.isEmpty) {
      _setError('Vui lòng nhập tên thành phố.');
      return;
    }

    _setLoading();
    try {
      if (!await _connectivityService.hasConnection) {
        await _useCacheOrThrow();
        return;
      }

      final weather = await _weatherService.getCurrentWeatherByCity(query);
      final forecastData = await _weatherService.getForecast(query);
      await _saveLoadedData(weather, forecastData);
      _lastCity = weather.cityName.isNotEmpty ? weather.cityName : query;
      _lastQueryWasLocation = false;
      await _addRecentSearch(_lastCity!);
      _setLoaded();
    } on WeatherException catch (error) {
      if (error.code == 404) {
        _setError('Không tìm thấy thành phố');
        return;
      }
      await _fallbackToCache(error.message);
    } catch (_) {
      await _fallbackToCache('Không thể lấy dữ liệu thời tiết.');
    }
  }

  Future<void> fetchWeatherByLocation() async {
    _setLoading();
    try {
      if (!await _connectivityService.hasConnection) {
        await _useCacheOrThrow();
        return;
      }

      final position = await _locationService.getCurrentLocation();
      final weather = await _weatherService.getCurrentWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );
      final forecastData = await _weatherService.getForecastByCoordinates(
        position.latitude,
        position.longitude,
      );
      await _saveLoadedData(weather, forecastData);
      _lastCity = weather.cityName;
      _lastQueryWasLocation = true;
      _setLoaded();
    } on LocationException catch (error) {
      _setError(error.message);
    } on WeatherException catch (error) {
      await _fallbackToCache(error.message);
    } catch (_) {
      await _fallbackToCache('Không thể lấy vị trí hiện tại.');
    }
  }

  Future<void> refreshWeather() async {
    if (_lastQueryWasLocation) {
      await fetchWeatherByLocation();
      return;
    }

    final city = _lastCity ?? currentWeather?.cityName;
    if (city == null || city.isEmpty) {
      await loadCachedWeather();
      return;
    }
    await fetchWeatherByCity(city);
  }

  Future<void> loadCachedWeather({bool silent = false}) async {
    final cachedWeather = await _storageService.getCachedWeather();
    final cachedForecast = await _storageService.getCachedForecast();
    cacheTime = await _storageService.getCacheTime();

    if (cachedWeather == null) {
      if (!silent) {
        _setError('Chưa có dữ liệu thời tiết đã lưu.');
      }
      return;
    }

    currentWeather = cachedWeather;
    forecast = cachedForecast;
    _lastCity = cachedWeather.cityName;
    isUsingCachedData = true;
    state = WeatherState.loaded;
    errorMessage = 'Đang hiển thị dữ liệu đã lưu';
    if (!silent) {
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String cityName) async {
    final city = cityName.trim();
    if (city.isEmpty) {
      return;
    }

    final exists = favoriteCities
        .any((item) => item.toLowerCase() == city.toLowerCase());
    if (exists) {
      favoriteCities = favoriteCities
          .where((item) => item.toLowerCase() != city.toLowerCase())
          .toList();
    } else {
      favoriteCities = [city, ...favoriteCities].take(5).toList();
    }
    await _storageService.saveFavoriteCities(favoriteCities);
    notifyListeners();
  }

  Future<void> updateSettings(WeatherSettings value) async {
    settings = value;
    await _storageService.saveSettings(settings);
    notifyListeners();
  }

  bool isFavorite(String cityName) {
    return favoriteCities
        .any((item) => item.toLowerCase() == cityName.toLowerCase());
  }

  Future<void> _saveLoadedData(
    WeatherModel weather,
    List<ForecastModel> forecastData,
  ) async {
    currentWeather = weather;
    forecast = forecastData;
    await _storageService.saveWeatherData(weather);
    await _storageService.saveForecastData(forecastData);
    cacheTime = DateTime.now();
  }

  Future<void> _addRecentSearch(String city) async {
    recentSearches = [
      city,
      ...recentSearches.where(
        (item) => item.toLowerCase() != city.toLowerCase(),
      ),
    ].take(8).toList();
    await _storageService.saveRecentSearches(recentSearches);
  }

  Future<void> _fallbackToCache(String message) async {
    final cachedWeather = await _storageService.getCachedWeather();
    if (cachedWeather == null) {
      _setError(message);
      return;
    }
    await loadCachedWeather();
  }

  Future<void> _useCacheOrThrow() async {
    final cachedWeather = await _storageService.getCachedWeather();
    if (cachedWeather == null) {
      _setError('Không có mạng và chưa có dữ liệu đã lưu.');
      return;
    }
    await loadCachedWeather();
  }

  void _setLoading() {
    state = WeatherState.loading;
    errorMessage = null;
    isUsingCachedData = false;
    notifyListeners();
  }

  void _setLoaded() {
    state = WeatherState.loaded;
    errorMessage = null;
    isUsingCachedData = false;
    notifyListeners();
  }

  void _setError(String message) {
    state = WeatherState.error;
    errorMessage = message;
    isUsingCachedData = false;
    notifyListeners();
  }
}
