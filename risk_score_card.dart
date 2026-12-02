import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class RiskScoreCard extends StatefulWidget {
  final double score;
  final String skinType;
  final String lastUpdated;
  final VoidCallback? onTap;

  const RiskScoreCard({
    super.key,
    required this.score,
    required this.skinType,
    required this.lastUpdated,
    this.onTap,
  });

  @override
  State<RiskScoreCard> createState() => _RiskScoreCardState();
}

class _RiskScoreCardState extends State<RiskScoreCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.score / 100,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _riskLabel {
    if (widget.score <= 25) return 'Low Risk';
    if (widget.score <= 50) return 'Moderate Risk';
    if (widget.score <= 75) return 'High Risk';
    return 'Very High Risk';
  }

  String get _riskDescription {
    if (widget.score <= 25) {
      return 'Your skin is in great condition today. Keep up the good habits!';
    }
    if (widget.score <= 50) {
      return 'Moderate environmental exposure. Apply SPF 30+ sunscreen.';
    }
    if (widget.score <= 75) {
      return 'High risk detected. Limit outdoor activity and use SPF 50+.';
    }
    return 'Critical risk! Consider consulting a dermatologist today.';
  }

  IconData get _riskIcon {
    if (widget.score <= 25) return Icons.check_circle_rounded;
    if (widget.score <= 50) return Icons.info_rounded;
    if (widget.score <= 75) return Icons.warning_rounded;
    return Icons.dangerous_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final riskColor = AppColors.getRiskColor(widget.score);
    final riskGradient = AppColors.getRiskGradient(widget.score);

    return AppCard(
      onTap: widget.onTap,
      padding: const EdgeInsets.all(20),
      gradient: isDark ? AppColors.darkCardGradient : null,
      border: Border.all(
        color: riskColor.withOpacity(0.3),
        width: 1.5,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Circular progress gauge
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, _) {
                  return CircularPercentIndicator(
                    radius: 60,
                    lineWidth: 10,
                    percent: _progressAnimation.value.clamp(0.0, 1.0),
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.score.toInt().toString(),
                          style: AppTextStyles.riskScoreSmall.copyWith(
                            color: riskColor,
                          ),
                        ),
                        Text(
                          '/ 100',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                    progressColor: riskColor,
                    backgroundColor: riskColor.withOpacity(0.12),
                    circularStrokeCap: CircularStrokeCap.round,
                    animation: false,
                  );
                },
              ),

              const SizedBox(width: 20),

              // Risk details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_riskIcon, size: 16, color: riskColor),
                        const SizedBox(width: 6),
                        Text(
                          'Skin Risk Score',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: riskGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _riskLabel,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _riskDescription,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Risk meter bar
          _RiskMeterBar(score: widget.score),

          const SizedBox(height: 12),

          // Bottom meta row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.face_retouching_natural_rounded,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Skin: ${widget.skinType}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Updated: ${widget.lastUpdated}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              if (widget.onTap != null)
                Row(
                  children: [
                    Text(
                      'Details',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Risk Meter Bar ────────────────────────────────────────────────────────────
class _RiskMeterBar extends StatelessWidget {
  final double score;

  const _RiskMeterBar({required this.score});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Gradient bar with indicator
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Background gradient bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(
                  colors: [
                    AppColors.riskLow,
                    AppColors.riskModerate,
                    AppColors.riskHigh,
                    AppColors.riskVeryHigh,
                  ],
                ),
              ),
            ),
            // Indicator thumb
            Positioned(
              left: ((score / 100) * (MediaQuery.of(context).size.width - 80))
                  .clamp(0, double.infinity),
              top: -4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.getRiskColor(score),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.getRiskColor(score).withOpacity(0.4),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Low', style: AppTextStyles.labelSmall.copyWith(color: AppColors.riskLow)),
            Text('Moderate', style: AppTextStyles.labelSmall.copyWith(color: AppColors.riskModerate)),
            Text('High', style: AppTextStyles.labelSmall.copyWith(color: AppColors.riskHigh)),
            Text('Critical', style: AppTextStyles.labelSmall.copyWith(color: AppColors.riskVeryHigh)),
          ],
        ),
      ],
    );
  }
}
