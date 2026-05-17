import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';

class HourlyForecastList extends StatelessWidget {
  const HourlyForecastList({
    super.key,
    required this.forecast,
    required this.temperatureUnit,
    required this.use24Hour,
  });

  final List<ForecastModel> forecast;
  final String temperatureUnit;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final items = forecast.take(10).toList();
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dự báo theo giờ',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 146,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                width: 96,
                padding: const EdgeInsets.all(12),
                decoration: AppDecorations.card(
                  color: AppColors.surface,
                  radius: AppRadii.card,
                  shadow: false,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormatter.time(item.dateTime, use24Hour: use24Hour),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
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
                    Text(
                      _formatTemp(item.temperature),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTemp(double value) {
    final converted = temperatureUnit == 'fahrenheit' ? value * 9 / 5 + 32 : value;
    final suffix = temperatureUnit == 'fahrenheit' ? '°F' : '°C';
    return '${converted.round()}$suffix';
  }
}
