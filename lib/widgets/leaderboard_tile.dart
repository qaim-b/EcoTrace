import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/leaderboard_entry.dart';
import '../utils/helpers.dart';

// single row in the leaderboard list
// top 3 get special medal styling

class LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final bool isCurrentUser;

  const LeaderboardTile({
    super.key,
    required this.entry,
    required this.rank,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTopThree = rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppTheme.primaryTeal.withOpacity(0.08)
            : AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        border: isCurrentUser
            ? Border.all(color: AppTheme.primaryTeal.withOpacity(0.3))
            : null,
        boxShadow: isTopThree ? AppTheme.cardShadow : null,
      ),
      child: Row(
        children: [
          // rank indicator
          SizedBox(
            width: 32,
            child: isTopThree
                ? _buildMedal()
                : Text(
                    '#$rank',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
          const SizedBox(width: 10),
          // avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: _getAvatarColor(),
            child: Text(
              entry.name.isNotEmpty ? entry.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // name and level
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrentUser ? FontWeight.w800 : FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  'Lv.${entry.level} ${entry.levelName}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          // xp
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.totalXp}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.xpGold,
                ),
              ),
              const Text(
                'XP',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                ),
              ),
            ],
          ),
          // streak indicator
          if (entry.currentStreak > 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.streakOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 10)),
                  const SizedBox(width: 2),
                  Text(
                    '${entry.currentStreak}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.streakOrange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMedal() {
    final medals = ['', '🥇', '🥈', '🥉'];
    return Text(
      medals[rank],
      style: const TextStyle(fontSize: 20),
      textAlign: TextAlign.center,
    );
  }

  Color _getAvatarColor() {
    // deterministic color from name hash so its consistent
    final colors = [
      AppTheme.primaryTeal,
      AppTheme.secondaryBlue,
      AppTheme.success,
      AppTheme.badgePurple,
      AppTheme.info,
      AppTheme.accentSand,
      AppTheme.streakOrange,
    ];
    final hash = entry.name.hashCode.abs();
    return colors[hash % colors.length];
  }
}
