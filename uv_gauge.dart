import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class UVGauge extends StatefulWidget {
  final double uvIndex;

  const UVGauge({super.key, required this.uvIndex});

  @override
  State<UVGauge> createState() => _UVGaugeState();
}

class _UVGaugeState extends State<UVGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sweepAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _sweepAnim = Tween<double>(begin: 0, end: widget.uvIndex / 11).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _uvLabel {
    if (widget.uvIndex < 3) return 'Low';
    if (widget.uvIndex < 6) return 'Moderate';
    if (widget.uvIndex < 8) return 'High';
    if (widget.uvIndex < 11) return 'Very High';
    return 'Extreme';
  }

  String get _spfAdvice {
    if (widget.uvIndex < 3) return 'No SPF needed';
    if (widget.uvIndex < 6) return 'Use SPF 30+';
    if (widget.uvIndex < 8) return 'Use SPF 50+';
    return 'Avoid direct sun';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = AppColors.getUVColor(widget.uvIndex);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny_rounded, color: color, size: 18),
              const SizedBox(width: 6),
              Text('UV Index', style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: _sweepAnim,
            builder: (context, _) {
              return CustomPaint(
                size: const Size(double.infinity, 80),
                painter: _SemicircleGaugePainter(
                  value: _sweepAnim.value.clamp(0, 1),
                  color: color,
                  isDark: isDark,
                ),
                child: SizedBox(
                  height: 80,
                  child: Align(
                    alignment: const Alignment(0, 0.6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.uvIndex.toStringAsFixed(1),
                          style: AppTextStyles.metricValue
                              .copyWith(color: color),
                        ),
                        Text(
                          _uvLabel,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: color),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _spfAdvice,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelMedium.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _SemicircleGaugePainter extends CustomPainter {
  final double value;
  final Color color;
  final bool isDark;

  const _SemicircleGaugePainter({
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.42;
    const startAngle = 3.14159; // π (left)
    const sweepMax = 3.14159; // π (semicircle)

    // Background arc
    final bgPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.grey).withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepMax,
      false,
      bgPaint,
    );

    // Colored segments
    const segmentColors = [
      AppColors.uvLow,
      AppColors.uvModerate,
      AppColors.uvHigh,
      AppColors.uvVeryHigh,
      AppColors.uvExtreme,
    ];
    final segmentSweep = sweepMax / 5;
    for (int i = 0; i < 5; i++) {
      final filled = (value * 5 - i).clamp(0.0, 1.0);
      if (filled <= 0) break;
      final segPaint = Paint()
        ..color = segmentColors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + i * segmentSweep,
        segmentSweep * filled,
        false,
        segPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SemicircleGaugePainter old) =>
      old.value != value;
}
