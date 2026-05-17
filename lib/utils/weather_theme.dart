import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import 'app_theme.dart';

class WeatherTheme {
  static LinearGradient backgroundGradient(WeatherModel? weather) {
    final condition = weather?.mainCondition.toLowerCase() ?? '';
    final isNight = weather?.icon.endsWith('n') ?? false;

    if (isNight) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFDDEAF7), Color(0xFFEEF6FC), AppColors.background],
      );
    }

    if (condition.contains('rain') ||
        condition.contains('drizzle') ||
        condition.contains('thunderstorm')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD9E8F1), Color(0xFFEAF4FB), Color(0xFFF8FBFF)],
      );
    }

    if (condition.contains('cloud')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE2EBF3), Color(0xFFF2F7FB), Color(0xFFF8FBFF)],
      );
    }

    if (condition.contains('clear')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD7ECFF), Color(0xFFFFF1C8), Color(0xFFF8FBFF)],
      );
    }

    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD8EEFB), AppColors.background, AppColors.surface],
    );
  }

  static bool isDark(WeatherModel? weather) {
    return false;
  }
}
