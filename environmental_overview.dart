import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class EnvironmentalOverview extends StatelessWidget {
  final double uvIndex;
  final int aqi;
  final double temperature;
  final double humidity;
  final double windSpeed;
  final int rainProbability;
  final VoidCallback? onViewAll;

  const EnvironmentalOverview({
    super.key,
    required this.uvIndex,
    required this.aqi,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.rainProbability,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Row 1: UV + AQI (large cards)
        Row(
          children: [
            Expanded(
              child: _EnvCard(
                icon: Icons.wb_sunny_rounded,
                title: 'UV Index',
                value: uvIndex.toStringAsFixed(1),
                subtitle: _uvLabel(uvIndex),
                color: AppColors.getUVColor(uvIndex),
                progressValue: uvIndex / 11,
                skinAdvice: _uvSkinAdvice(uvIndex),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _EnvCard(
                icon: Icons.air_rounded,
                title: 'Air Quality',
                value: aqi.toString(),
                subtitle: _aqiLabel(aqi),
                color: AppColors.getAQIColor(aqi),
                progressValue: aqi / 300,
                skinAdvice: _aqiSkinAdvice(aqi),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2: Humidity + Wind + Rain (compact row)
        Row(
          children: [
            Expanded(
              child: _CompactEnvCard(
                icon: Icons.water_drop_rounded,
                title: 'Humidity',
                value: '${humidity.toInt()}%',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CompactEnvCard(
                icon: Icons.wind_power_rounded,
                title: 'Wind',
                value: '${windSpeed.toInt()} km/h',
                color: AppColors.tertiary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CompactEnvCard(
                icon: Icons.umbrella_rounded,
                title: 'Rain',
                value: '$rainProbability%',
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _uvLabel(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very High';
    return 'Extreme';
  }

  String _uvSkinAdvice(double uv) {
    if (uv < 3) return 'No protection needed';
    if (uv < 6) return 'SPF 30+ recommended';
    if (uv < 8) return 'SPF 50+ essential';
    return 'Avoid direct sun exposure';
  }

  String _aqiLabel(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy (Sensitive)';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  String _aqiSkinAdvice(int aqi) {
    if (aqi <= 50) return 'Air is clean';
    if (aqi <= 100) return 'Sensitive skin — take care';
    if (aqi <= 150) return 'Limit prolonged exposure';
    return 'Stay indoors if possible';
  }
}

// ── Large Env Card ────────────────────────────────────────────────────────────
class _EnvCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final double progressValue;
  final String skinAdvice;

  const _EnvCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.progressValue,
    required this.skinAdvice,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  subtitle,
                  style: AppTextStyles.labelSmall.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.metricValue.copyWith(color: color),
          ),
          Text(
            title,
            style: AppTextStyles.metricLabel.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressValue.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            skinAdvice,
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Compact Env Card ──────────────────────────────────────────────────────────
class _CompactEnvCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _CompactEnvCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(color: color),
          ),
          Text(
            title,
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
