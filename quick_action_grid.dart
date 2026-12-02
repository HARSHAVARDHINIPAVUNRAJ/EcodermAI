import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';

class QuickActionGrid extends StatelessWidget {
  const QuickActionGrid({super.key});

  static final List<_QuickAction> _actions = [
    _QuickAction(
      icon: Icons.document_scanner_rounded,
      label: AppStrings.scanSkin,
      color: AppColors.primary,
      gradient: AppColors.primaryGradient,
      route: AppRoutes.skinAnalysis,
      isPrimary: true,
    ),
    _QuickAction(
      icon: Icons.upload_rounded,
      label: AppStrings.uploadImage,
      color: AppColors.secondary,
      gradient: AppColors.secondaryGradient,
      route: AppRoutes.skinAnalysis,
      isPrimary: true,
    ),
    _QuickAction(
      icon: Icons.air_rounded,
      label: AppStrings.environmentalRisk,
      color: AppColors.tertiary,
      route: AppRoutes.environment,
    ),
    _QuickAction(
      icon: Icons.bar_chart_rounded,
      label: AppStrings.myReports,
      color: AppColors.accent,
      route: AppRoutes.reports,
    ),
    _QuickAction(
      icon: Icons.local_hospital_rounded,
      label: AppStrings.nearbyDermatologist,
      color: AppColors.error,
      route: AppRoutes.nearbyDoctors,
    ),
    _QuickAction(
      icon: Icons.smart_toy_rounded,
      label: AppStrings.aiChatbot,
      color: AppColors.accent,
      route: AppRoutes.chatbot,
    ),
    _QuickAction(
      icon: Icons.shield_rounded,
      label: AppStrings.riskAssessment,
      color: AppColors.warning,
      route: AppRoutes.riskAssessment,
    ),
    _QuickAction(
      icon: Icons.tips_and_updates_rounded,
      label: AppStrings.healthTips,
      color: AppColors.secondaryDark,
      route: AppRoutes.dashboard,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Primary actions (large cards, 2 columns)
          Row(
            children: [
              Expanded(
                child: _PrimaryActionCard(action: _actions[0]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PrimaryActionCard(action: _actions[1]),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Secondary actions (small tiles, 3 per row)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.0,
            ),
            itemCount: _actions.length - 2,
            itemBuilder: (context, index) {
              return _SmallActionTile(action: _actions[index + 2]);
            },
          ),
        ],
      ),
    );
  }
}

// ── Primary Action Card ───────────────────────────────────────────────────────
class _PrimaryActionCard extends StatelessWidget {
  final _QuickAction action;

  const _PrimaryActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, action.route),
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          gradient: action.gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: action.color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Background icon watermark
            Positioned(
              right: -10,
              bottom: -10,
              child: Icon(
                action.icon,
                size: 64,
                color: Colors.white.withOpacity(0.12),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(action.icon, color: Colors.white, size: 18),
                  ),
                  Text(
                    action.label,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small Action Tile ─────────────────────────────────────────────────────────
class _SmallActionTile extends StatelessWidget {
  final _QuickAction action;

  const _SmallActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, action.route),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.15)
                  : AppColors.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: action.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(action.icon, color: action.color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: AppTextStyles.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data Model ────────────────────────────────────────────────────────────────
class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final LinearGradient? gradient;
  final String route;
  final bool isPrimary;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    this.gradient,
    required this.route,
    this.isPrimary = false,
  });
}
