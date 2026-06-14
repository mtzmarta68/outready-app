import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class ActivityScoreRing extends StatelessWidget {
  final int score;
  const ActivityScoreRing({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forScore(score);

    return Column(
      children: [
        SizedBox(
          width:  180,
          height: 180,
          child: CustomPaint(
            painter: _RingPainter(score: score, color: color),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      fontSize:   52,
                      fontWeight: FontWeight.w700,
                      color:      color,
                    ),
                  ),
                  Text(
                    'out of 100',
                    style: TextStyle(
                      fontSize: 13,
                      color:    AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppStrings.activityScore,
          style: const TextStyle(
            color:    AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final int   score;
  final Color color;
  _RingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const stroke = 10.0;

    // Background ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color       = AppColors.border
        ..style       = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    // Score arc
    final sweep = 2 * math.pi * (score / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color       = color
        ..style       = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap   = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.score != score;
}

