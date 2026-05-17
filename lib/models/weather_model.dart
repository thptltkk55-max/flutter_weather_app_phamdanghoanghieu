class WeatherModel {
  const WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.description,
    required this.icon,
    required this.mainCondition,
    required this.dateTime,
    required this.tempMin,
    required this.tempMax,
    this.visibility,
    this.cloudiness,
  });

  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final String description;
  final String icon;
  final String mainCondition;
  final DateTime dateTime;
  final double tempMin;
  final double tempMax;
  final int? visibility;
  final int? cloudiness;

  factory WeatherModel.fromApiJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weather = (json['weather'] as List<dynamic>?)?.firstOrNull
            as Map<String, dynamic>? ??
        {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? {};
    final timestamp = (json['dt'] as num?)?.toInt();

    return WeatherModel(
      cityName: (json['name'] ?? '').toString(),
      country: (sys['country'] ?? '').toString(),
      temperature: _toDouble(main['temp']),
      feelsLike: _toDouble(main['feels_like']),
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: _toDouble(wind['speed']),
      pressure: (main['pressure'] as num?)?.toInt() ?? 0,
      description: (weather['description'] ?? '').toString(),
      icon: (weather['icon'] ?? '').toString(),
      mainCondition: (weather['main'] ?? '').toString(),
      dateTime: timestamp == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      tempMin: _toDouble(main['temp_min']),
      tempMax: _toDouble(main['temp_max']),
      visibility: (json['visibility'] as num?)?.toInt(),
      cloudiness: (clouds['all'] as num?)?.toInt(),
    );
  }

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: (json['cityName'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      temperature: _toDouble(json['temperature']),
      feelsLike: _toDouble(json['feelsLike']),
      humidity: (json['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: _toDouble(json['windSpeed']),
      pressure: (json['pressure'] as num?)?.toInt() ?? 0,
      description: (json['description'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
      mainCondition: (json['mainCondition'] ?? '').toString(),
      dateTime:
          DateTime.tryParse((json['dateTime'] ?? '').toString()) ??
              DateTime.now(),
      tempMin: _toDouble(json['tempMin']),
      tempMax: _toDouble(json['tempMax']),
      visibility: (json['visibility'] as num?)?.toInt(),
      cloudiness: (json['cloudiness'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityName': cityName,
      'country': country,
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'pressure': pressure,
      'description': description,
      'icon': icon,
      'mainCondition': mainCondition,
      'dateTime': dateTime.toIso8601String(),
      'tempMin': tempMin,
      'tempMax': tempMax,
      'visibility': visibility,
      'cloudiness': cloudiness,
    };
  }

  static double _toDouble(dynamic value) {
    return (value as num?)?.toDouble() ?? 0;
  }
}
