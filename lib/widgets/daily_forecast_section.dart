import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';

class DailyForecastSection extends StatelessWidget {
  const DailyForecastSection({
    super.key,
    required this.forecast,
    required this.temperatureUnit,
  });

  final List<ForecastModel> forecast;
  final String temperatureUnit;

  @override
  Widget build(BuildContext context) {
    final daily = _groupByDay(forecast);
    if (daily.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dự báo các ngày tới',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 10),
        ...daily.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: AppDecorations.card(
              color: AppColors.surface,
              shadow: false,
            ),
            child: Row(
              children: [
                CachedNetworkImage(
                  imageUrl: WeatherService.getIconUrl(item.icon),
                  width: 48,
                  height: 48,
                  errorWidget: (context, url, error) =>
                      const Icon(
                    Icons.cloud_rounded,
                    size: 40,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormatter.day(item.date),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_formatTemp(item.minTemp)} / ${_formatTemp(item.maxTemp)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<_DailyForecast> _groupByDay(List<ForecastModel> data) {
    final grouped = <DateTime, List<ForecastModel>>{};
    for (final item in data) {
      final date = DateTime(item.dateTime.year, item.dateTime.month, item.dateTime.day);
      grouped.putIfAbsent(date, () => []).add(item);
    }

    return grouped.entries.take(5).map((entry) {
      final values = entry.value;
      final display = values.reduce((a, b) {
        final aDistance = (a.dateTime.hour - 12).abs();
        final bDistance = (b.dateTime.hour - 12).abs();
        return aDistance <= bDistance ? a : b;
      });
      return _DailyForecast(
        date: entry.key,
        minTemp: values.map((e) => e.tempMin).reduce((a, b) => a < b ? a : b),
        maxTemp: values.map((e) => e.tempMax).reduce((a, b) => a > b ? a : b),
        description: display.description,
        icon: display.icon,
      );
    }).toList();
  }

  String _formatTemp(double value) {
    final converted = temperatureUnit == 'fahrenheit' ? value * 9 / 5 + 32 : value;
    final suffix = temperatureUnit == 'fahrenheit' ? '°F' : '°C';
    return '${converted.round()}$suffix';
  }
}

class _DailyForecast {
  const _DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.icon,
  });

  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String icon;
}
