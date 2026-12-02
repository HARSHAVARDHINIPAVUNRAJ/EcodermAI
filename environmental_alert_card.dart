import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class EnvironmentalAlertCard extends StatelessWidget {
  final double uvIndex;
  final int aqi;
  final double temperature;

  const EnvironmentalAlertCard({
    super.key,
    required this.uvIndex,
    required this.aqi,
    required this.temperature,
  });

  List<_Alert> get _alerts {
    final alerts = <_Alert>[];
    if (uvIndex > 6) {
      alerts.add(_Alert(
        icon: Icons.wb_sunny_rounded,
        title: 'High UV Alert',
        message: 'UV index ${uvIndex.toStringAsFixed(1)} — Apply SPF 50+ before going outside.',
        color: AppColors.warning,
        severity: 'High',
      ));
    }
    if (aqi > 100) {
      alerts.add(_Alert(
        icon: Icons.air_rounded,
        title: 'Poor Air Quality',
        message: 'AQI $aqi — Wear a mask and use antioxidant skincare today.',
        color: AppColors.error,
        severity: 'Warning',
      ));
    }
    if (temperature > 35) {
      alerts.add(_Alert(
        icon: Icons.thermostat_rounded,
        title: 'Extreme Heat',
        message: 'Temperature ${temperature.toStringAsFixed(1)}°C — Stay hydrated and limit outdoor time.',
        color: AppColors.riskHigh,
        severity: 'Caution',
      ));
    }
    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    final alerts = _alerts;
    if (alerts.isEmpty) {
      return AppCard(
        color: AppColors.successLight,
        padding: const EdgeInsets.all(14),
        hasShadow: false,
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Environmental conditions are favorable today. No alerts.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.secondaryDark,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: alerts.map((alert) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            color: alert.color.withOpacity(0.08),
            padding: const EdgeInsets.all(14),
            hasShadow: false,
            border: Border.all(color: alert.color.withOpacity(0.3)),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: alert.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(alert.icon, color: alert.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(alert.title,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: alert.color,
                              )),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: alert.color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(alert.severity,
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(alert.message,
                          style: AppTextStyles.bodySmall.copyWith(
                            height: 1.4,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Alert {
  final IconData icon;
  final String title, message, severity;
  final Color color;

  const _Alert({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    required this.severity,
  });
}
