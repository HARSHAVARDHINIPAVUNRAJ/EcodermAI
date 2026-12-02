import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class WeeklyTrendChart extends StatefulWidget {
  final bool isDark;

  const WeeklyTrendChart({super.key, required this.isDark});

  @override
  State<WeeklyTrendChart> createState() => _WeeklyTrendChartState();
}

class _WeeklyTrendChartState extends State<WeeklyTrendChart> {
  int _selectedMetric = 0;

  final _metrics = ['UV Index', 'AQI', 'Temperature', 'Humidity'];

  // Mock weekly data
  final _data = {
    'UV Index': [4.2, 5.8, 6.8, 7.1, 6.3, 5.5, 4.9],
    'AQI': [65.0, 82.0, 87.0, 95.0, 78.0, 71.0, 68.0],
    'Temperature': [29.0, 31.0, 32.4, 33.1, 30.8, 29.5, 28.7],
    'Humidity': [62.0, 65.0, 68.0, 72.0, 66.0, 64.0, 61.0],
  };

  final _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Color get _metricColor {
    switch (_selectedMetric) {
      case 0: return AppColors.warning;
      case 1: return AppColors.error;
      case 2: return AppColors.riskHigh;
      case 3: return AppColors.primary;
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = _data[_metrics[_selectedMetric]]!;
    final maxVal = values.reduce((a, b) => a > b ? a : b) * 1.2;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('7-Day Trend', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),

          // Metric selector chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _metrics.asMap().entries.map((entry) {
                final isSelected = entry.key == _selectedMetric;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedMetric = entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _metricColor
                          : _metricColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? _metricColor
                            : _metricColor.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      entry.value,
                      style: AppTextStyles.labelMedium.copyWith(
                        color:
                            isSelected ? Colors.white : _metricColor,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Line chart
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxVal,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxVal / 4,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: widget.isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= _days.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          _days[idx],
                          style: AppTextStyles.labelSmall.copyWith(
                            color: widget.isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        );
                      },
                      reservedSize: 28,
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: widget.isDark
                        ? AppColors.cardDark
                        : Colors.white,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          '${_days[spot.x.toInt()]}\n${spot.y.toStringAsFixed(1)}',
                          AppTextStyles.labelSmall.copyWith(
                            color: _metricColor,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: values.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value);
                    }).toList(),
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: _metricColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) =>
                          FlDotCirclePainter(
                        radius: 4,
                        color: Colors.white,
                        strokeWidth: 2,
                        strokeColor: _metricColor,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          _metricColor.withOpacity(0.2),
                          _metricColor.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
              duration: const Duration(milliseconds: 400),
            ),
          ),
        ],
      ),
    );
  }
}
