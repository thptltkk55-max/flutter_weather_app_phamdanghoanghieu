import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/weather_theme.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/custom_error_widget.dart';
import '../widgets/daily_forecast_section.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/loading_shimmer.dart';
import 'forecast_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final weather = provider.currentWeather;

        return Container(
          decoration: BoxDecoration(
            gradient: WeatherTheme.backgroundGradient(weather),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                'Weather App',
                style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Tìm kiếm',
                  onPressed: () => _openSearch(context),
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: 'Vị trí hiện tại',
                  onPressed: provider.fetchWeatherByLocation,
                  icon: const Icon(Icons.my_location_rounded),
                ),
                IconButton(
                  tooltip: 'Cài đặt',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                  icon: const Icon(Icons.settings_rounded),
                ),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: provider.refreshWeather,
              child: _Body(provider: provider),
            ),
          ),
        );
      },
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.provider});

  final WeatherProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.state == WeatherState.loading && provider.currentWeather == null) {
      return const LoadingShimmer();
    }

    if (provider.state == WeatherState.error && provider.currentWeather == null) {
      return CustomErrorWidget(
        message: provider.errorMessage ?? 'Đã có lỗi xảy ra.',
        onRetry: provider.refreshWeather,
        onSearch: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
      );
    }

    final weather = provider.currentWeather;
    if (weather == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: AppDecorations.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bắt đầu bằng một thành phố',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nhập tên thành phố hoặc dùng vị trí hiện tại để xem thời tiết.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SearchScreen()),
                      ),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Tìm thành phố'),
                    ),
                    OutlinedButton.icon(
                      onPressed: provider.fetchWeatherByLocation,
                      icon: const Icon(Icons.my_location_rounded),
                      label: const Text('Vị trí hiện tại'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (provider.isUsingCachedData)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.offline_bolt_rounded,
                  size: 20,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.cacheTime == null
                        ? 'Đang hiển thị dữ liệu đã lưu'
                        : 'Đang hiển thị dữ liệu đã lưu lúc ${DateFormatter.dateTime(provider.cacheTime!, use24Hour: provider.settings.use24Hour)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        CurrentWeatherCard(
          weather: weather,
          temperatureUnit: provider.settings.temperatureUnit,
          use24Hour: provider.settings.use24Hour,
          isFavorite: provider.isFavorite(weather.cityName),
          onToggleFavorite: () => provider.toggleFavorite(weather.cityName),
        ),
        const SizedBox(height: 22),
        HourlyForecastList(
          forecast: provider.forecast,
          temperatureUnit: provider.settings.temperatureUnit,
          use24Hour: provider.settings.use24Hour,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: DailyForecastSection(
                forecast: provider.forecast,
                temperatureUnit: provider.settings.temperatureUnit,
              ),
            ),
          ],
        ),
        if (provider.forecast.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ForecastScreen()),
              ),
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('Xem dự báo chi tiết'),
            ),
          ),
        ],
      ],
    );
  }
}
