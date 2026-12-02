import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class PollutantsCard extends StatelessWidget {
  final double pm25;
  final double pm10;
  final double ozone;
  final double no2;
  final double co;

  const PollutantsCard({
    super.key,
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.no2,
    required this.co,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pollutants = [
      _Pollutant(name: 'PM2.5', value: pm25, unit: 'µg/m³', max: 75, color: AppColors.error, desc: 'Fine particulate matter. Clogs pores and causes inflammation.'),
      _Pollutant(name: 'PM10', value: pm10, unit: 'µg/m³', max: 150, color: AppColors.warning, desc: 'Coarse particles. Irritates sensitive skin.'),
      _Pollutant(name: 'Ozone O₃', value: ozone, unit: 'µg/m³', max: 180, color: AppColors.accent, desc: 'High ozone depletes Vitamin E in skin.'),
      _Pollutant(name: 'NO₂', value: no2, unit: 'µg/m³', max: 100, color: AppColors.diseaseRosacea, desc: 'Nitrogen dioxide. Triggers redness and rosacea.'),
      _Pollutant(name: 'CO', value: co, unit: 'mg/m³', max: 4, color: AppColors.diseaseDermatitis, desc: 'Carbon monoxide. Reduces skin oxygenation.'),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.science_rounded,
                    color: AppColors.error, size: 18),
              ),
              const SizedBox(width: 10),
              Text('Air Pollutants', style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 16),
          ...pollutants.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _PollutantRow(pollutant: p, isDark: isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _PollutantRow extends StatelessWidget {
  final _Pollutant pollutant;
  final bool isDark;

  const _PollutantRow({required this.pollutant, required this.isDark});

  String get _level {
    final ratio = pollutant.value / pollutant.max;
    if (ratio < 0.25) return 'Good';
    if (ratio < 0.5) return 'Moderate';
    if (ratio < 0.75) return 'High';
    return 'Very High';
  }

  @override
  Widget build(BuildContext context) {
    final ratio = (pollutant.value / pollutant.max).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(pollutant.name,
                    style: AppTextStyles.labelLarge),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: pollutant.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_level,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: pollutant.color)),
                ),
              ],
            ),
            Text(
              '${pollutant.value.toStringAsFixed(1)} ${pollutant.unit}',
              style: AppTextStyles.labelMedium
                  .copyWith(color: pollutant.color),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 5,
            backgroundColor: pollutant.color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(pollutant.color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          pollutant.desc,
          style: AppTextStyles.bodySmall.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

class _Pollutant {
  final String name, unit, desc;
  final double value, max;
  final Color color;

  const _Pollutant({
    required this.name,
    required this.value,
    required this.unit,
    required this.max,
    required this.color,
    required this.desc,
  });
}
