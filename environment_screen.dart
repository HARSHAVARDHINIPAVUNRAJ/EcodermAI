import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../widgets/uv_gauge.dart';
import '../widgets/aqi_gauge.dart';
import '../widgets/pollutants_card.dart';
import '../widgets/weekly_trend_chart.dart';
import '../widgets/environmental_alert_card.dart';

class EnvironmentScreen extends StatefulWidget {
  const EnvironmentScreen({super.key});

  @override
  State<EnvironmentScreen> createState() => _EnvironmentScreenState();
}

class _EnvironmentScreenState extends State<EnvironmentScreen>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;

  // Mock environmental data
  final double _uvIndex = 6.8;
  final int _aqi = 87;
  final double _temperature = 32.4;
  final double _humidity = 68.0;
  final double _windSpeed = 14.2;
  final int _rainProbability = 20;
  final double _pm25 = 24.8;
  final double _pm10 = 48.3;
  final double _ozone = 88.0;
  final double _no2 = 32.1;
  final double _co = 0.6;
  final int _pollenCount = 52;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxScrolled) => [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            floating: false,
            backgroundColor:
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeaderGradient(isDark),
            ),
            title: Text(AppStrings.environmentTitle,
                style: AppTextStyles.appBarTitle),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () {/* TODO: refresh env data */},
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 8),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Air Quality'),
                Tab(text: 'Weekly Trend'),
              ],
              labelStyle: AppTextStyles.labelMedium,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(isDark),
            _buildAirQualityTab(isDark),
            _buildWeeklyTrendTab(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderGradient(bool isDark) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0ABFBC), Color(0xFF2ECC8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
          child: Row(
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.environmentMonitoring,
                      style: AppTextStyles.titleMedium.copyWith(
                          color: Colors.white),
                    ),
                    Text(
                      'Real-time environmental skin risk analysis',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Overview Tab ─────────────────────────────────────────────────────────
  Widget _buildOverviewTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Alerts
          EnvironmentalAlertCard(
            uvIndex: _uvIndex,
            aqi: _aqi,
            temperature: _temperature,
          ),
          const SizedBox(height: 16),

          // UV + AQI gauges
          Row(
            children: [
              Expanded(
                child: UVGauge(uvIndex: _uvIndex),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AQIGauge(aqi: _aqi),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Weather metrics grid
          _buildWeatherMetricsGrid(isDark),
          const SizedBox(height: 14),

          // Skin impact card
          _buildSkinImpactCard(isDark),
          const SizedBox(height: 14),

          // Pollen count
          _buildPollenCard(isDark),
        ],
      ),
    );
  }

  Widget _buildWeatherMetricsGrid(bool isDark) {
    final metrics = [
      _Metric(
        icon: Icons.thermostat_rounded,
        label: 'Temperature',
        value: '${_temperature.toStringAsFixed(1)}°C',
        color: AppColors.warning,
      ),
      _Metric(
        icon: Icons.water_drop_rounded,
        label: 'Humidity',
        value: '${_humidity.toInt()}%',
        color: AppColors.primary,
      ),
      _Metric(
        icon: Icons.wind_power_rounded,
        label: 'Wind Speed',
        value: '${_windSpeed.toInt()} km/h',
        color: AppColors.tertiary,
      ),
      _Metric(
        icon: Icons.umbrella_rounded,
        label: 'Rain Prob.',
        value: '$_rainProbability%',
        color: AppColors.accent,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.8,
      ),
      itemCount: metrics.length,
      itemBuilder: (context, i) {
        final m = metrics[i];
        return AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: m.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(m.icon, color: m.color, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(m.value,
                      style: AppTextStyles.titleSmall
                          .copyWith(color: m.color)),
                  Text(m.label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      )),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSkinImpactCard(bool isDark) {
    final impacts = [
      _SkinImpact(label: 'UV Damage Risk', level: _uvIndex / 11, color: AppColors.getUVColor(_uvIndex)),
      _SkinImpact(label: 'Pollution Exposure', level: _aqi / 300, color: AppColors.getAQIColor(_aqi)),
      _SkinImpact(label: 'Dehydration Risk', level: (_temperature - 20) / 20, color: AppColors.warning),
      _SkinImpact(label: 'Pore Clogging', level: _pm25 / 100, color: AppColors.accent),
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
                  color: AppColors.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.face_retouching_natural_rounded,
                    color: AppColors.secondary, size: 18),
              ),
              const SizedBox(width: 10),
              Text('Skin Impact Analysis',
                  style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 16),
          ...impacts.map(
            (imp) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(imp.label, style: AppTextStyles.bodySmall),
                      Text(
                        '${(imp.level * 100).clamp(0, 100).toInt()}%',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: imp.color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: imp.level.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: imp.color.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(imp.color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPollenCard(bool isDark) {
    final pollenLevel = _pollenCount > 100
        ? 'Very High'
        : _pollenCount > 50
            ? 'High'
            : _pollenCount > 20
                ? 'Moderate'
                : 'Low';
    final pollenColor = _pollenCount > 100
        ? AppColors.error
        : _pollenCount > 50
            ? AppColors.warning
            : _pollenCount > 20
                ? AppColors.riskModerate
                : AppColors.success;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: pollenColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.grass_rounded, color: pollenColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Pollen Count', style: AppTextStyles.titleSmall),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: pollenColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(pollenLevel,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: pollenColor)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$_pollenCount grains/m³',
                  style: AppTextStyles.metricValue
                      .copyWith(color: pollenColor),
                ),
                Text(
                  'High pollen can trigger allergic skin reactions',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Air Quality Tab ──────────────────────────────────────────────────────
  Widget _buildAirQualityTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          PollutantsCard(
            pm25: _pm25,
            pm10: _pm10,
            ozone: _ozone,
            no2: _no2,
            co: _co,
          ),
          const SizedBox(height: 16),
          _buildAQIHealthCard(isDark),
        ],
      ),
    );
  }

  Widget _buildAQIHealthCard(bool isDark) {
    final color = AppColors.getAQIColor(_aqi);
    final advice = _aqi <= 50
        ? 'Air quality is good. It\'s a great day to be outdoors!'
        : _aqi <= 100
            ? 'Air quality is acceptable. Unusually sensitive people should limit prolonged outdoor exertion.'
            : _aqi <= 150
                ? 'Members of sensitive groups may experience health effects. Use SPF and limit exposure.'
                : 'Everyone may begin to experience health effects. Wear a mask and use barrier skincare.';

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.health_and_safety_rounded,
                    color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Health Advice', style: AppTextStyles.titleSmall),
                  Text(
                    'AQI: $_aqi — ${_aqiLabel(_aqi)}',
                    style: AppTextStyles.labelMedium.copyWith(color: color),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(advice,
              style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          _buildSkinAdviceRow(
              Icons.face_retouching_natural_rounded,
              'Skin Advice',
              _aqi > 100
                  ? 'Use antioxidant serum and barrier cream today.'
                  : 'Normal skincare routine is sufficient.',
              color),
        ],
      ),
    );
  }

  Widget _buildSkinAdviceRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.labelMedium
                      .copyWith(color: color)),
              Text(value, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  String _aqiLabel(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  // ── Weekly Trend Tab ─────────────────────────────────────────────────────
  Widget _buildWeeklyTrendTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          WeeklyTrendChart(isDark: isDark),
          const SizedBox(height: 16),
          _buildWeekSummaryCard(isDark),
        ],
      ),
    );
  }

  Widget _buildWeekSummaryCard(bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('7-Day Summary', style: AppTextStyles.titleSmall),
          const SizedBox(height: 14),
          _WeekSummaryRow(label: 'Avg UV Index', value: '5.2', icon: Icons.wb_sunny_rounded, color: AppColors.warning),
          _WeekSummaryRow(label: 'Avg AQI', value: '92', icon: Icons.air_rounded, color: AppColors.getAQIColor(92)),
          _WeekSummaryRow(label: 'Peak Temperature', value: '35.1°C', icon: Icons.thermostat_rounded, color: AppColors.error),
          _WeekSummaryRow(label: 'Avg Humidity', value: '65%', icon: Icons.water_drop_rounded, color: AppColors.primary),
          _WeekSummaryRow(label: 'Rainy Days', value: '2 days', icon: Icons.umbrella_rounded, color: AppColors.accent, showDivider: false),
        ],
      ),
    );
  }
}

class _WeekSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool showDivider;

  const _WeekSummaryRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
              Text(value,
                  style: AppTextStyles.titleSmall.copyWith(color: color)),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _Metric {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _Metric(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});
}

class _SkinImpact {
  final String label;
  final double level;
  final Color color;

  const _SkinImpact(
      {required this.label, required this.level, required this.color});
}
