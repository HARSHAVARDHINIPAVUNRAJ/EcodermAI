import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class AISummaryCard extends StatefulWidget {
  final double riskScore;
  final double uvIndex;
  final int aqi;
  final double humidity;
  final String skinType;

  const AISummaryCard({
    super.key,
    required this.riskScore,
    required this.uvIndex,
    required this.aqi,
    required this.humidity,
    required this.skinType,
  });

  @override
  State<AISummaryCard> createState() => _AISummaryCardState();
}

class _AISummaryCardState extends State<AISummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _typingController;
  late Animation<int> _typingAnimation;
  String _fullText = '';
  bool _isTyping = true;

  @override
  void initState() {
    super.initState();
    _fullText = _generateSummary();
    _typingController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _fullText.length * 18),
    );
    _typingAnimation = IntTween(begin: 0, end: _fullText.length).animate(
      CurvedAnimation(parent: _typingController, curve: Curves.linear),
    );
    _typingController.forward().then((_) {
      if (mounted) setState(() => _isTyping = false);
    });
  }

  String _generateSummary() {
    final risk = widget.riskScore;
    final uv = widget.uvIndex;
    final aqi = widget.aqi;
    final skinType = widget.skinType;

    StringBuffer sb = StringBuffer();

    if (risk <= 25) {
      sb.write(
          'Your skin health looks great today! Environmental conditions are favorable. ');
    } else if (risk <= 50) {
      sb.write(
          'Moderate risk detected based on current environmental exposure. ');
    } else if (risk <= 75) {
      sb.write(
          'High environmental risk today — take protective measures. ');
    } else {
      sb.write(
          'Very high skin risk! Immediate precautions strongly recommended. ');
    }

    if (uv > 6) {
      sb.write('UV Index is ${uv.toStringAsFixed(1)} (High) — apply SPF 50+ sunscreen. ');
    } else if (uv > 3) {
      sb.write('UV Index is moderate — SPF 30 sunscreen recommended. ');
    }

    if (aqi > 150) {
      sb.write('Air quality is poor — wear a mask outdoors. ');
    } else if (aqi > 100) {
      sb.write('Moderate air pollution — consider reducing outdoor exposure. ');
    }

    if (skinType == 'Sensitive' || skinType == 'Dry') {
      sb.write('Your $skinType skin needs extra hydration and gentle care today.');
    } else {
      sb.write('Maintain your regular skincare routine and stay hydrated.');
    }

    return sb.toString();
  }

  @override
  void dispose() {
    _typingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Health Summary',
                    style: AppTextStyles.titleSmall,
                  ),
                  Text(
                    'Powered by EcoDerm AI',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (_isTyping)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Divider
          Divider(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            height: 1,
          ),

          const SizedBox(height: 14),

          // Typing text
          AnimatedBuilder(
            animation: _typingAnimation,
            builder: (context, _) {
              final text =
                  _fullText.substring(0, _typingAnimation.value);
              return RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    height: 1.6,
                  ),
                  children: [
                    TextSpan(text: text),
                    if (_isTyping)
                      TextSpan(
                        text: '▋',
                        style: TextStyle(
                          color: AppColors.primary.withOpacity(0.7),
                          fontWeight: FontWeight.w100,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Quick recommendation chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _buildRecommendationChips(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRecommendationChips() {
    final chips = <_ChipData>[];

    if (widget.uvIndex > 3) {
      chips.add(_ChipData(
        icon: Icons.wb_sunny_rounded,
        label: 'Apply Sunscreen',
        color: AppColors.warning,
      ));
    }
    if (widget.aqi > 100) {
      chips.add(_ChipData(
        icon: Icons.masks_rounded,
        label: 'Wear Mask',
        color: AppColors.error,
      ));
    }
    if (widget.humidity > 70) {
      chips.add(_ChipData(
        icon: Icons.water_drop_rounded,
        label: 'Moisturize',
        color: AppColors.primary,
      ));
    }
    chips.add(_ChipData(
      icon: Icons.local_drink_rounded,
      label: 'Stay Hydrated',
      color: AppColors.tertiary,
    ));

    return chips
        .map(
          (c) => Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: c.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.color.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(c.icon, size: 13, color: c.color),
                const SizedBox(width: 5),
                Text(
                  c.label,
                  style: AppTextStyles.labelSmall.copyWith(color: c.color),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}

class _ChipData {
  final IconData icon;
  final String label;
  final Color color;

  const _ChipData(
      {required this.icon, required this.label, required this.color});
}
