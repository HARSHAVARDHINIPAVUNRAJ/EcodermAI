import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/risk_score_card.dart';
import '../widgets/weather_strip.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/ai_summary_card.dart';
import '../widgets/environmental_overview.dart';
import '../widgets/health_tips_carousel.dart';
import '../widgets/recent_scans_row.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  bool _isRefreshing = false;

  // Mock data — replaced by real provider values in production
  final double _riskScore = 42.0;
  final double _uvIndex = 6.8;
  final int _aqi = 87;
  final double _temperature = 32.4;
  final double _humidity = 68.0;
  final String _weather = 'Partly Cloudy';
  final String _userName = 'Alex';

  @override
  bool get wantKeepAlive => true;

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    // TODO: Trigger provider refresh for weather + risk data
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppColors.primary,
        displacement: 60,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // ── Gradient Header ──────────────────────────────────────────
            _buildSliverHeader(isDark),

            // ── Body ─────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Risk Score + Greeting
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: RiskScoreCard(
                      score: _riskScore,
                      skinType: 'Normal',
                      lastUpdated: 'Just now',
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.riskAssessment),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Environmental strip
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: WeatherStrip(
                      temperature: _temperature,
                      humidity: _humidity,
                      uvIndex: _uvIndex,
                      aqi: _aqi,
                      weather: _weather,
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.environment),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Actions
                  const SectionHeader(
                    title: AppStrings.quickActions,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                  ),
                  const QuickActionGrid(),

                  const SizedBox(height: 24),

                  // AI Health Summary
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AISummaryCard(
                      riskScore: _riskScore,
                      uvIndex: _uvIndex,
                      aqi: _aqi,
                      humidity: _humidity,
                      skinType: 'Normal',
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Environmental overview cards
                  const SectionHeader(
                    title: AppStrings.environmentalConditions,
                    actionText: 'View All',
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: EnvironmentalOverview(
                      uvIndex: _uvIndex,
                      aqi: _aqi,
                      temperature: _temperature,
                      humidity: _humidity,
                      windSpeed: 14,
                      rainProbability: 20,
                      onViewAll: () => Navigator.pushNamed(
                          context, AppRoutes.environment),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent scans
                  const SectionHeader(
                    title: 'Recent Scans',
                    actionText: 'View All',
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                  ),
                  const RecentScansRow(),

                  const SizedBox(height: 24),

                  // Health tips carousel
                  const SectionHeader(
                    title: 'Daily Health Tips',
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                  ),
                  const HealthTipsCarousel(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverHeader(bool isDark) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor:
          isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.dashboardGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: GreetingHeader(
                userName: _userName,
                riskScore: _riskScore,
              ),
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: isDark ? null : AppColors.primaryGradient,
              color: isDark ? AppColors.cardDark : null,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.health_and_safety_rounded,
              color: isDark ? AppColors.primaryLight : Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Eco',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                TextSpan(
                  text: 'Derm AI',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isDark
                        ? AppColors.primaryLight
                        : AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Notification bell
        Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              icon: Icon(
                Icons.notifications_rounded,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              onPressed: () {},
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        // Profile avatar
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.primaryDark
                  : AppColors.primaryContainer,
              border: Border.all(
                color: AppColors.primary.withOpacity(0.4),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
