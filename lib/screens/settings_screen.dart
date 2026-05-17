import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../utils/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final settings = provider.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card(shadow: false),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đơn vị nhiệt độ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'celsius',
                        label: Text('Celsius'),
                        icon: Icon(Icons.thermostat_rounded),
                      ),
                      ButtonSegment(
                        value: 'fahrenheit',
                        label: Text('Fahrenheit'),
                        icon: Icon(Icons.device_thermostat_rounded),
                      ),
                    ],
                    selected: {settings.temperatureUnit},
                    onSelectionChanged: (selected) {
                      provider.updateSettings(
                        settings.copyWith(temperatureUnit: selected.first),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: AppDecorations.card(shadow: false),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              title: const Text(
                'Định dạng giờ 24h',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                settings.use24Hour ? 'Ví dụ 14:30' : 'Ví dụ 2:30 PM',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              value: settings.use24Hour,
              onChanged: (value) {
                provider.updateSettings(settings.copyWith(use24Hour: value));
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card(
              color: AppColors.surface,
              shadow: false,
            ),
            child: Text(
              'Cài đặt được lưu bằng SharedPreferences và áp dụng ngay trên giao diện.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
