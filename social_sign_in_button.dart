import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SocialSignInButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String? iconAsset;
  final IconData? iconData;
  final bool useIcon;
  final Color? iconColor;

  const SocialSignInButton({
    super.key,
    required this.label,
    this.onPressed,
    this.iconAsset,
    this.iconData,
    this.useIcon = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              isDark ? AppColors.cardDark : Colors.white,
          foregroundColor:
              isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          side: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(isDark),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTextStyles.buttonTextSmall.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool isDark) {
    if (useIcon && iconAsset != null) {
      // Use a colored Google "G" icon fallback if asset not found
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderLight, width: 0.5),
        ),
        child: const Icon(
          Icons.g_mobiledata_rounded,
          size: 20,
          color: Color(0xFF4285F4),
        ),
      );
    }
    if (iconData != null) {
      return Icon(iconData, size: 22, color: iconColor ?? AppColors.primary);
    }
    return const SizedBox.shrink();
  }
}
