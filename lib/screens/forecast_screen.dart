import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Dự báo chi tiết')),
      body: provider.forecast.isEmpty
          ? Center(
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.screen),
                padding: const EdgeInsets.all(22),
                decoration: AppDecorations.card(shadow: false),
                child: Text(
                  'Chưa có dữ liệu dự báo.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screen),
              itemCount: provider.forecast.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = provider.forecast[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppDecorations.card(
                    color: AppColors.surface,
                    shadow: false,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.network(
                            WeatherService.getIconUrl(item.icon),
                            width: 48,
                            height: 48,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.cloud_rounded,
                              size: 40,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${DateFormatter.day(item.dateTime)} · ${DateFormat('dd/MM/yyyy').format(item.dateTime)}',
                                  softWrap: true,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormatter.time(
                                    item.dateTime,
                                    use24Hour: provider.settings.use24Hour,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.description,
                                  softWrap: true,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _formatTemp(
                                item.temperature,
                                provider.settings.temperatureUnit,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _ForecastInfoPill(
                            icon: Icons.water_drop_rounded,
                            text: 'Độ ẩm ${item.humidity}%',
                          ),
                          _ForecastInfoPill(
                            icon: Icons.air_rounded,
                            text: 'Gió ${item.windSpeed.toStringAsFixed(1)} m/s',
                          ),
                          _ForecastInfoPill(
                            icon: Icons.thermostat_rounded,
                            text:
                                '${_formatTemp(item.tempMin, provider.settings.temperatureUnit)} / ${_formatTemp(item.tempMax, provider.settings.temperatureUnit)}',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  String _formatTemp(double value, String unit) {
    final converted = unit == 'fahrenheit' ? value * 9 / 5 + 32 : value;
    final suffix = unit == 'fahrenheit' ? '°F' : '°C';
    return '${converted.round()}$suffix';
  }
}

class _ForecastInfoPill extends StatelessWidget {
  const _ForecastInfoPill({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.chip),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            text,
            softWrap: false,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
