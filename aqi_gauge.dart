import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';

class AQIGauge extends StatefulWidget {
  final int aqi;

  const AQIGauge({super.key, required this.aqi});

  @override
  State<AQIGauge> createState() => _AQIGaugeState();
}

class _AQIGaugeState extends State<AQIGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _valueAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _valueAnim = Tween<double>(begin: 0, end: widget.aqi.toDouble()).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _aqiLabel {
    if (widget.aqi <= 50) return 'Good';
    if (widget.aqi <= 100) return 'Moderate';
    if (widget.aqi <= 150) return 'Unhealthy*';
    if (widget.aqi <= 200) return 'Unhealthy';
    if (widget.aqi <= 300) return 'Very Bad';
    return 'Hazardous';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = AppColors.getAQIColor(widget.aqi);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.air_rounded, color: color, size: 18),
              const SizedBox(width: 6),
              Text('Air Quality', style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: _valueAnim,
            builder: (context, _) {
              return CustomPaint(
                size: const Size(double.infinity, 80),
                painter: _AQIPainter(
                  value: (_valueAnim.value / 300).clamp(0, 1),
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
                          _valueAnim.value.toInt().toString(),
                          style: AppTextStyles.metricValue
                              .copyWith(color: color),
                        ),
                        Text(
                          _aqiLabel,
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
              widget.aqi > 100 ? 'Wear mask outdoors' : 'Air safe for skin',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelMedium.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _AQIPainter extends CustomPainter {
  final double value;
  final Color color;
  final bool isDark;

  const _AQIPainter(
      {required this.value, required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.42;
    const startAngle = 3.14159;
    const sweepMax = 3.14159;

    final bgPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.grey).withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, sweepMax, false, bgPaint);

    if (value > 0) {
      final fgPaint = Paint()
        ..shader = LinearGradient(
          colors: [AppColors.aqiGood, AppColors.aqiModerate, color],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle, sweepMax * value, false, fgPaint);
    }
  }

  @override
  bool shouldRepaint(_AQIPainter old) => old.value != value;
}
