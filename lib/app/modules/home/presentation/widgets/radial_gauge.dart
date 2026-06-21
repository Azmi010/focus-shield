import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_shield/theme/colors.dart';
import 'dart:math' as math;

class RadialGauge extends StatelessWidget {
  final double percentage;
  final String centerText;
  final String subtitleText;
  final String bottomText;
  final Color progressColor;

  const RadialGauge({
    super.key,
    required this.percentage,
    required this.centerText,
    required this.subtitleText,
    required this.bottomText,
    required this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 236,
            height: 236,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: progressColor.withAlpha(30),
                  blurRadius: 44,
                  spreadRadius: 12,
                ),
              ],
            ),
          ),
          
          SizedBox(
            width: 210,
            height: 210,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: percentage.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return CustomPaint(
                  painter: _RadialProgressPainter(
                    percentage: value,
                    trackColor: AppColors.isThemeLight ? AppColors.primarySurfaceLg : AppColors.borderColor,
                    progressColor: progressColor,
                  ),
                );
              },
            ),
          ),
          
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subtitleText,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                centerText,
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColorPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                bottomText,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColorSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RadialProgressPainter extends CustomPainter {
  final double percentage;
  final Color trackColor;
  final Color progressColor;

  _RadialProgressPainter({
    required this.percentage,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 14.0;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (percentage <= 0.0) return;

    final Paint progressPaint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    
    progressPaint.shader = SweepGradient(
      colors: [
        progressColor.withAlpha(25),
        progressColor,
      ],
      stops: const [0.0, 1.0],
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);

    final double sweepAngle = 2 * math.pi * percentage;
    
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    final double endAngle = -math.pi / 2 + sweepAngle;
    final double capX = center.dx + radius * math.cos(endAngle);
    final double capY = center.dy + radius * math.sin(endAngle);
    final Offset capOffset = Offset(capX, capY);

    final Paint glowPaint = Paint()
      ..color = progressColor.withAlpha(255)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(capOffset, (strokeWidth / 2) + 5, glowPaint);

    final Paint capPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(capOffset, (strokeWidth / 2) - 2, capPaint);
  }

  @override
  bool shouldRepaint(covariant _RadialProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
