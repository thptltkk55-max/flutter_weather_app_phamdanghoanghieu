import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../utils/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm thành phố')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card(shadow: false),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Tên thành phố',
                    hintText: 'Ví dụ: Hanoi, Da Nang, Tokyo',
                    errorText: _localError,
                    prefixIcon: const Icon(Icons.location_city_rounded),
                  ),
                  onSubmitted: _submit,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: provider.state == WeatherState.loading
                        ? null
                        : () => _submit(_controller.text),
                    icon: provider.state == WeatherState.loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search_rounded),
                    label: const Text('Xem thời tiết'),
                  ),
                ),
              ],
            ),
          ),
          if (provider.errorMessage != null &&
              provider.state == WeatherState.error) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadii.control),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.22)),
              ),
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          _CitySection(
            title: 'Yêu thích',
            cities: provider.favoriteCities,
            emptyText: 'Bạn có thể lưu tối đa 5 thành phố yêu thích.',
            onTap: _submit,
          ),
          const SizedBox(height: 24),
          _CitySection(
            title: 'Tìm kiếm gần đây',
            cities: provider.recentSearches,
            emptyText: 'Lịch sử tìm kiếm sẽ xuất hiện ở đây.',
            onTap: _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit(String value) async {
    final query = value.trim();
    if (query.isEmpty) {
      setState(() => _localError = 'Vui lòng nhập tên thành phố.');
      return;
    }

    setState(() => _localError = null);
    final provider = context.read<WeatherProvider>();
    await provider.fetchWeatherByCity(query);
    if (!mounted) {
      return;
    }
    if (provider.state == WeatherState.loaded) {
      Navigator.of(context).pop();
    }
  }
}

class _CitySection extends StatelessWidget {
  const _CitySection({
    required this.title,
    required this.cities,
    required this.emptyText,
    required this.onTap,
  });

  final String title;
  final List<String> cities;
  final String emptyText;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: AppDecorations.card(shadow: false),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              if (cities.isEmpty)
                Text(
                  emptyText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: cities
                      .map(
                        (city) => ActionChip(
                          avatar: const Icon(Icons.place_rounded, size: 18),
                          label: Text(city),
                          onPressed: () => onTap(city),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
