import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';
import 'weather_detail_item.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.temperatureUnit,
    required this.use24Hour,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final WeatherModel weather;
  final String temperatureUnit;
  final bool use24Hour;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.cityName}, ${weather.country}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Cập nhật ${DateFormatter.dateTime(weather.dateTime, use24Hour: use24Hour)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: isFavorite ? 'Bỏ yêu thích' : 'Lưu yêu thích',
                onPressed: onToggleFavorite,
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              CachedNetworkImage(
                imageUrl: WeatherService.getIconUrl(weather.icon),
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                placeholder: (context, url) => const SizedBox(
                  width: 100,
                  height: 100,
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (context, url, error) =>
                    const Icon(
                  Icons.wb_cloudy_rounded,
                  size: 84,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formatTemp(weather.temperature),
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    Text(
                      weather.description.isEmpty
                          ? weather.mainCondition
                          : _capitalize(weather.description),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cảm nhận ${_formatTemp(weather.feelsLike)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 560;
              final childAspectRatio = isWide ? 2.8 : 1.85;
              return GridView.count(
                crossAxisCount: isWide ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  WeatherDetailItem(
                    icon: Icons.water_drop_rounded,
                    label: 'Độ ẩm',
                    value: '${weather.humidity}%',
                  ),
                  WeatherDetailItem(
                    icon: Icons.air_rounded,
                    label: 'Gió',
                    value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                  ),
                  WeatherDetailItem(
                    icon: Icons.speed_rounded,
                    label: 'Áp suất',
                    value: '${weather.pressure} hPa',
                  ),
                  WeatherDetailItem(
                    icon: Icons.thermostat_rounded,
                    label: 'Thấp / cao',
                    value:
                        '${_formatTemp(weather.tempMin)} / ${_formatTemp(weather.tempMax)}',
                  ),
                  if (weather.visibility != null)
                    WeatherDetailItem(
                      icon: Icons.visibility_rounded,
                      label: 'Tầm nhìn',
                      value: '${_formatDistance(weather.visibility!)} km',
                    ),
                  if (weather.cloudiness != null)
                    WeatherDetailItem(
                      icon: Icons.cloud_rounded,
                      label: 'Mây',
                      value: '${weather.cloudiness}%',
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatTemp(double value) {
    final converted = temperatureUnit == 'fahrenheit' ? value * 9 / 5 + 32 : value;
    final suffix = temperatureUnit == 'fahrenheit' ? '°F' : '°C';
    return '${converted.round()}$suffix';
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value[0].toUpperCase() + value.substring(1);
  }

  String _formatDistance(int meters) {
    final kilometers = meters / 1000;
    if (kilometers == kilometers.roundToDouble()) {
      return kilometers.round().toString();
    }
    return kilometers.toStringAsFixed(1);
  }
}
