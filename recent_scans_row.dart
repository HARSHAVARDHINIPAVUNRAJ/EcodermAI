import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_card.dart';

class RecentScansRow extends StatelessWidget {
  const RecentScansRow({super.key});

  static final List<_ScanRecord> _recentScans = [
    _ScanRecord(
      disease: 'Acne',
      confidence: 87.3,
      severity: 'Moderate',
      date: '2 hrs ago',
      color: AppColors.diseaseAcne,
      icon: Icons.face_retouching_natural_rounded,
    ),
    _ScanRecord(
      disease: 'Healthy Skin',
      confidence: 92.1,
      severity: 'None',
      date: 'Yesterday',
      color: AppColors.diseaseHealthy,
      icon: Icons.check_circle_rounded,
    ),
    _ScanRecord(
      disease: 'Eczema',
      confidence: 74.6,
      severity: 'Mild',
      date: '3 days ago',
      color: AppColors.diseaseEczema,
      icon: Icons.healing_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_recentScans.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.document_scanner_rounded,
                  size: 40, color: AppColors.borderLight),
              const SizedBox(height: 12),
              Text('No scans yet', style: AppTextStyles.titleSmall),
              const SizedBox(height: 4),
              Text(
                'Scan your skin to start tracking',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: _recentScans.length,
        itemBuilder: (context, index) {
          return _ScanCard(
            scan: _recentScans[index],
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.predictionResult),
          );
        },
      ),
    );
  }
}

class _ScanCard extends StatelessWidget {
  final _ScanRecord scan;
  final VoidCallback onTap;

  const _ScanCard({required this.scan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: scan.color.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: scan.color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: scan.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(scan.icon, size: 16, color: scan.color),
                ),
                Text(
                  '${scan.confidence.toStringAsFixed(0)}%',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: scan.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scan.disease,
                  style: AppTextStyles.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: scan.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      scan.severity,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: scan.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  scan.date,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanRecord {
  final String disease;
  final double confidence;
  final String severity;
  final String date;
  final Color color;
  final IconData icon;

  const _ScanRecord({
    required this.disease,
    required this.confidence,
    required this.severity,
    required this.date,
    required this.color,
    required this.icon,
  });
}
