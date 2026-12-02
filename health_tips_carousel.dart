import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HealthTipsCarousel extends StatefulWidget {
  const HealthTipsCarousel({super.key});

  @override
  State<HealthTipsCarousel> createState() => _HealthTipsCarouselState();
}

class _HealthTipsCarouselState extends State<HealthTipsCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _currentPage = 0;

  final List<_TipData> _tips = const [
    _TipData(
      icon: Icons.wb_sunny_rounded,
      title: 'Apply Sunscreen Daily',
      description:
          'Use broad-spectrum SPF 30+ every morning, even on cloudy days. Reapply every 2 hours when outdoors.',
      color: AppColors.warning,
      tag: 'UV Protection',
    ),
    _TipData(
      icon: Icons.water_drop_rounded,
      title: 'Stay Hydrated',
      description:
          'Drink at least 8 glasses of water daily. Proper hydration keeps skin elastic and reduces dryness.',
      color: AppColors.primary,
      tag: 'Hydration',
    ),
    _TipData(
      icon: Icons.air_rounded,
      title: 'Protect Against Pollution',
      description:
          'Use antioxidant-rich skincare on high-AQI days. Wash your face after coming home from polluted areas.',
      color: AppColors.tertiary,
      tag: 'Anti-Pollution',
    ),
    _TipData(
      icon: Icons.nightlight_round,
      title: 'Nighttime Skin Repair',
      description:
          'Apply moisturizer before bed. Skin regenerates during sleep — retinol or hyaluronic acid works best.',
      color: AppColors.accent,
      tag: 'Night Care',
    ),
    _TipData(
      icon: Icons.restaurant_rounded,
      title: 'Skin-Friendly Diet',
      description:
          'Consume foods rich in vitamins C and E, omega-3 fatty acids, and antioxidants for glowing skin.',
      color: AppColors.secondary,
      tag: 'Nutrition',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _tips.length,
            itemBuilder: (context, index) {
              return _TipCard(tip: _tips[index]);
            },
          ),
        ),
        const SizedBox(height: 10),
        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _tips.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == _currentPage ? 16 : 6,
              height: 6,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: i == _currentPage
                    ? AppColors.primary
                    : AppColors.borderLight,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  final _TipData tip;

  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: tip.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: tip.color.withOpacity(0.25),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tip.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(tip.icon, color: tip.color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: tip.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tip.tag,
                        style:
                            AppTextStyles.tag.copyWith(color: tip.color),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tip.title,
                  style: AppTextStyles.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  tip.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final String tag;

  const _TipData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.tag,
  });
}
