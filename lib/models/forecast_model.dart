class ForecastModel {
  const ForecastModel({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
  });

  final DateTime dateTime;
  final double temperature;
  final String description;
  final String icon;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;

  factory ForecastModel.fromApiJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weather = (json['weather'] as List<dynamic>?)?.firstOrNull
            as Map<String, dynamic>? ??
        {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final timestamp = (json['dt'] as num?)?.toInt();

    return ForecastModel(
      dateTime: timestamp == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      temperature: _toDouble(main['temp']),
      description: (weather['description'] ?? '').toString(),
      icon: (weather['icon'] ?? '').toString(),
      tempMin: _toDouble(main['temp_min']),
      tempMax: _toDouble(main['temp_max']),
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: _toDouble(wind['speed']),
    );
  }

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    return ForecastModel(
      dateTime:
          DateTime.tryParse((json['dateTime'] ?? '').toString()) ??
              DateTime.now(),
      temperature: _toDouble(json['temperature']),
      description: (json['description'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
      tempMin: _toDouble(json['tempMin']),
      tempMax: _toDouble(json['tempMax']),
      humidity: (json['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: _toDouble(json['windSpeed']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dateTime': dateTime.toIso8601String(),
      'temperature': temperature,
      'description': description,
      'icon': icon,
      'tempMin': tempMin,
      'tempMax': tempMax,
      'humidity': humidity,
      'windSpeed': windSpeed,
    };
  }

  static double _toDouble(dynamic value) {
    return (value as num?)?.toDouble() ?? 0;
  }
}
