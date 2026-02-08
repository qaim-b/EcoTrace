import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../config/theme.dart';
import '../models/challenge.dart';

// card widget for displaying a challenge with progress
// used in both the challenges list and the home dashboard

class ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final UserChallenge? userChallenge;
  final VoidCallback? onTap;

  const ChallengeCard({
    super.key,
    required this.challenge,
    this.userChallenge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive =
        userChallenge?.status == ChallengeStatus.inProgress;
    final isCompleted = userChallenge?.isCompleted ?? false;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppTheme.success.withOpacity(0.05)
              : AppTheme.surfaceCard,
          borderRadius: AppTheme.radiusMedium,
          boxShadow: AppTheme.cardShadow,
          border: isActive
              ? Border.all(color: AppTheme.primaryTeal.withOpacity(0.3))
              : isCompleted
                  ? Border.all(color: AppTheme.success.withOpacity(0.3))
                  : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // challenge icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _getDifficultyColor().withOpacity(0.1),
                    borderRadius: AppTheme.radiusSmall,
                  ),
                  child: Center(
                    child: Text(
                      challenge.icon,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isCompleted
                              ? AppTheme.success
                              : AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          _buildTag(
                            challenge.difficultyLabel,
                            _getDifficultyColor(),
                          ),
                          const SizedBox(width: 6),
                          _buildTag(
                            '${challenge.xpReward} XP',
                            AppTheme.xpGold,
                          ),
                          const SizedBox(width: 6),
                          _buildTag(
                            '${challenge.durationDays}d',
                            AppTheme.textLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isCompleted)
                  const Icon(Icons.check_circle, color: AppTheme.success, size: 24),
              ],
            ),
            if (isActive && userChallenge != null) ...[
              const SizedBox(height: 12),
              LinearPercentIndicator(
                padding: EdgeInsets.zero,
                lineHeight: 6,
                percent: (userChallenge!.progress / 100).clamp(0.0, 1.0),
                backgroundColor: AppTheme.primaryTeal.withOpacity(0.1),
                progressColor: AppTheme.primaryTeal,
                barRadius: const Radius.circular(3),
                animation: true,
              ),
              const SizedBox(height: 4),
              Text(
                '${userChallenge!.progress}% complete',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _getDifficultyColor() {
    switch (challenge.difficulty) {
      case ChallengeDifficulty.easy:
        return AppTheme.success;
      case ChallengeDifficulty.medium:
        return AppTheme.warning;
      case ChallengeDifficulty.hard:
        return AppTheme.error;
    }
  }
}
