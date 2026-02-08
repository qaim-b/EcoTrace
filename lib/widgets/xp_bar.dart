import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../config/theme.dart';

// shows the user's current level and xp progress
// used in profile and home screens

class XpBar extends StatelessWidget {
  final int level;
  final String levelName;
  final double progress; // 0.0 to 1.0
  final int xpToNext;
  final int totalXp;
  final bool compact;

  const XpBar({
    super.key,
    required this.level,
    required this.levelName,
    required this.progress,
    required this.xpToNext,
    required this.totalXp,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact();
    return _buildFull();
  }

  Widget _buildFull() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // level badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: AppTheme.radiusSmall,
                ),
                child: Center(
                  child: Text(
                    '$level',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      levelName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '$totalXp XP total',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              // xp to next level
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.xpGold.withOpacity(0.1),
                  borderRadius: AppTheme.radiusSmall,
                ),
                child: Text(
                  level >= 10 ? 'MAX' : '$xpToNext XP to go',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.xpGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 8,
            percent: progress.clamp(0.0, 1.0),
            backgroundColor: AppTheme.xpGold.withOpacity(0.12),
            progressColor: AppTheme.xpGold,
            barRadius: const Radius.circular(4),
            animation: true,
            animationDuration: 800,
          ),
        ],
      ),
    );
  }

  Widget _buildCompact() {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '$level',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                levelName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 3),
              LinearPercentIndicator(
                padding: EdgeInsets.zero,
                lineHeight: 5,
                percent: progress.clamp(0.0, 1.0),
                backgroundColor: AppTheme.xpGold.withOpacity(0.12),
                progressColor: AppTheme.xpGold,
                barRadius: const Radius.circular(3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
