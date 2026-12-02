import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

class DoctorFilterSheet extends StatefulWidget {
  final String currentSort;
  final double minRating;
  final void Function({required String sortBy, required double minRating}) onApply;

  const DoctorFilterSheet({
    super.key,
    required this.currentSort,
    required this.minRating,
    required this.onApply,
  });

  @override
  State<DoctorFilterSheet> createState() => _DoctorFilterSheetState();
}

class _DoctorFilterSheetState extends State<DoctorFilterSheet> {
  late String _sortBy;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    _sortBy = widget.currentSort;
    _minRating = widget.minRating;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('Filter & Sort', style: AppTextStyles.titleLarge),
          const SizedBox(height: 20),

          Text('Sort By', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              _SortOption(label: 'Nearest', value: 'nearest', groupValue: _sortBy,
                  icon: Icons.near_me_rounded, onChanged: (v) => setState(() => _sortBy = v!)),
              const SizedBox(width: 10),
              _SortOption(label: 'Rating', value: 'rating', groupValue: _sortBy,
                  icon: Icons.star_rounded, onChanged: (v) => setState(() => _sortBy = v!)),
              const SizedBox(width: 10),
              _SortOption(label: 'Open Now', value: 'open', groupValue: _sortBy,
                  icon: Icons.access_time_rounded, onChanged: (v) => setState(() => _sortBy = v!)),
            ],
          ),

          const SizedBox(height: 20),

          Text('Minimum Rating', style: AppTextStyles.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
              Expanded(
                child: Slider(
                  value: _minRating,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: _minRating.toStringAsFixed(1),
                  activeColor: AppColors.warning,
                  onChanged: (v) => setState(() => _minRating = v),
                ),
              ),
              Text(
                _minRating.toStringAsFixed(1),
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.warning,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Reset',
                  onPressed: () {
                    setState(() { _sortBy = 'nearest'; _minRating = 0; });
                  },
                  type: AppButtonType.outlined,
                  size: AppButtonSize.medium,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GradientButton(
                  label: 'Apply Filters',
                  onPressed: () {
                    widget.onApply(sortBy: _sortBy, minRating: _minRating);
                    Navigator.pop(context);
                  },
                  height: 52,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label, value, groupValue;
  final IconData icon;
  final ValueChanged<String?> onChanged;

  const _SortOption({
    required this.label, required this.value, required this.groupValue,
    required this.icon, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? Colors.white : AppColors.primary),
            const SizedBox(width: 5),
            Text(label, style: AppTextStyles.labelMedium.copyWith(
              color: isSelected ? Colors.white : AppColors.primary,
            )),
          ],
        ),
      ),
    );
  }
}
