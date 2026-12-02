import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class WeatherStrip extends StatelessWidget {
  final double temperature;
  final double humidity;
  final double uvIndex;
  final int aqi;
  final String weather;
  final VoidCallback? onTap;

  const WeatherStrip({
    super.key,
    required this.temperature,
    required this.humidity,
    required this.uvIndex,
    required this.aqi,
    required this.weather,
    this.onTap,
  });

  IconData get _weatherIcon {
    final w = weather.toLowerCase();
    if (w.contains('sunny') || w.contains('clear')) return Icons.wb_sunny_rounded;
    if (w.contains('cloudy')) return Icons.cloud_rounded;
    if (w.contains('rain')) return Icons.grain_rounded;
    if (w.contains('storm')) return Icons.thunderstorm_rounded;
    if (w.contains('fog') || w.contains('mist')) return Icons.foggy;
    return Icons.wb_partly_cloudy_rounded;
  }

  Color get _weatherIconColor {
    final w = weather.toLowerCase();
    if (w.contains('sunny') || w.contains('clear')) return AppColors.warning;
    if (w.contains('rain')) return AppColors.primary;
    if (w.contains('storm')) return AppColors.accent;
    return AppColors.tertiary;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Top row: weather icon + temp + condition
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _weatherIconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_weatherIcon, color: _weatherIconColor, size: 28),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        temperature.toStringAsFixed(1),
                        style: AppTextStyles.weatherTemp.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '°C',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    weather,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Divider
          Divider(
            height: 1,
            color:
                isDark ? AppColors.borderDark : AppColors.borderLight,
          ),

          const SizedBox(height: 14),

          // Metric chips row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MetricChip(
                icon: Icons.wb_sunny_rounded,
                label: 'UV',
                value: uvIndex.toStringAsFixed(1),
                color: AppColors.getUVColor(uvIndex),
              ),
              _VerticalDivider(),
              _MetricChip(
                icon: Icons.air_rounded,
                label: 'AQI',
                value: aqi.toString(),
                color: AppColors.getAQIColor(aqi),
              ),
              _VerticalDivider(),
              _MetricChip(
                icon: Icons.water_drop_rounded,
                label: 'Humidity',
                value: '${humidity.toInt()}%',
                color: AppColors.primary,
              ),
              _VerticalDivider(),
              _MetricChip(
                icon: Icons.thermostat_rounded,
                label: 'Feels',
                value: '${(temperature - 2).toInt()}°',
                color: AppColors.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.titleSmall.copyWith(color: color),
        ),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      height: 40,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }
}
