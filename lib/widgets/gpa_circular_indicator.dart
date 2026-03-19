import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CircularGpaIndicator extends StatelessWidget {
  final double gpa;
  final double maxGpa;
  final double size;

  const CircularGpaIndicator({
    super.key,
    required this.gpa,
    this.maxGpa = 100.0,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = (gpa / maxGpa).clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 12,
              color: AppTheme.surface.withValues(alpha: 0.5),
            ),
          ),
          // Progress Circle with Gradient (Simulated via shader or custom painter if needed, but for now using primary color)
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: percentage,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              color: AppTheme.primary,
            ),
          ),
          // GPA Text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                child: Text(
                  gpa.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Text(
                'GPA',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
