import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../config/theme.dart';
import '../utils/helpers.dart';

// the main carbon footprint card that shows on the home dashboard
// displays today's total with a circular progress indicator

class CarbonCard extends StatelessWidget {
  final double todayCarbon;
  final double targetCarbon;
  final String rating;

  const CarbonCard({
    super.key,
    required this.todayCarbon,
    required this.targetCarbon,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (todayCarbon / targetCarbon).clamp(0.0, 1.0);

    // color changes based on how close to (or over) the target
    final progressColor = _getProgressColor(progress);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: AppTheme.radiusLarge,
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today\'s Footprint',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Helpers.formatCarbon(todayCarbon),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'CO\u2082 equivalent',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: AppTheme.radiusXL,
                      ),
                      child: Text(
                        _getRatingText(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CircularPercentIndicator(
                radius: 52,
                lineWidth: 8,
                percent: progress,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'of target',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                progressColor: progressColor,
                backgroundColor: Colors.white.withOpacity(0.15),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 1200,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // equivalent visualization
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: AppTheme.radiusSmall,
            ),
            child: Text(
              'Equivalent to ${Helpers.carbonEquivalent(todayCarbon)}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress <= 0.5) return const Color(0xFF4ADE80); // green
    if (progress <= 0.8) return const Color(0xFFFBBF24); // yellow
    return const Color(0xFFF87171); // red
  }

  String _getRatingText() {
    switch (rating) {
      case 'Great':
        return 'Great job! Below target';
      case 'Okay':
        return 'Not bad, keep going!';
      default:
        return 'Try to reduce tomorrow';
    }
  }
}
