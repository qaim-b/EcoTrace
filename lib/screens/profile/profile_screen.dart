import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
// import '../../models/badge.dart';
import '../../models/badge.dart' as model;
import '../../providers/auth_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/xp_bar.dart';
import '../../widgets/custom_button.dart';
import 'edit_profile_screen.dart';

// profile screen - user stats, badges, achievements, and settings
// this is the "brag" screen where users can see all their accomplishments

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    // get earned badges
    final List<model.Badge> earnedBadges = user.earnedBadgeIds
        .map((id) => model.BadgeRepository.getBadge(id))
        .whereType<model.Badge>()
        .toList();

    // get locked badges to show as "to earn"
    final List<model.Badge> lockedBadges = model.BadgeRepository.allBadges
        .where((b) => !earnedBadges.contains(b))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 22),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // profile header
            _buildProfileHeader(context, user.name, user.email, user.photoUrl),
            const SizedBox(height: 20),

            // level and xp progress
            XpBar(
              level: auth.userLevel,
              levelName: auth.userLevelName,
              progress: auth.levelProgress,
              xpToNext: auth.xpToNext,
              totalXp: user.totalXp,
            ),
            const SizedBox(height: 20),

            // stats grid
            _buildStatsGrid(user),
            const SizedBox(height: 24),

            // earned badges
            _buildSectionHeader(
              'Badges Earned',
              count: earnedBadges.length,
              total: model.BadgeRepository.allBadges.length,
            ),
            const SizedBox(height: 12),
            if (earnedBadges.isEmpty)
              _buildEmptyBadges()
            else
              _buildBadgeGrid(earnedBadges, earned: true),
            const SizedBox(height: 20),

            // locked badges
            _buildSectionHeader('Badges to Earn', count: lockedBadges.length),
            const SizedBox(height: 12),
            _buildBadgeGrid(lockedBadges, earned: false),
            const SizedBox(height: 24),

            // streak info
            _buildStreakCard(user.currentStreak, user.longestStreak),
            const SizedBox(height: 24),

            // member since
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: AppTheme.radiusMedium,
              ),
              child: Column(
                children: [
                  const Text(
                    '🌊',
                    style: TextStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Member since ${Helpers.formatDate(user.joinedAt)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // sign out button
            CustomButton(
              label: 'Sign Out',
              onPressed: () => _handleSignOut(context),
              isOutlined: true,
              icon: Icons.logout,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    String name,
    String email,
    String? photoUrl,
  ) {
    return Column(
      children: [
        // avatar
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: AppTheme.softShadow,
          ),
          child: Center(
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(dynamic user) {
    return Row(
      children: [
        _buildStatTile('🔥', '${user.currentStreak}', 'Day Streak'),
        const SizedBox(width: 10),
        _buildStatTile('📊', '${user.activitiesLogged}', 'Activities'),
        const SizedBox(width: 10),
        _buildStatTile('🏆', '${user.challengesCompleted}', 'Challenges'),
        const SizedBox(width: 10),
        _buildStatTile(
          '🌿',
          Helpers.formatCarbon(user.totalCarbonSaved),
          'CO\u2082 Saved',
        ),
      ],
    );
  }

  Widget _buildStatTile(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: AppTheme.radiusMedium,
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {int? count, int? total}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
        const Spacer(),
        if (count != null)
          Text(
            total != null ? '$count / $total' : '$count',
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _buildBadgeGrid(List<model.Badge> badges, {required bool earned}) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: badges.map((badge) {
        return _buildBadgeTile(badge, earned);
      }).toList(),
    );
  }

  Widget _buildBadgeTile(model.Badge badge, bool earned) {
    final rarityColors = {
      model.BadgeRarity.common: AppTheme.textLight,
      model.BadgeRarity.uncommon: AppTheme.success,
      model.BadgeRarity.rare: AppTheme.info,
      model.BadgeRarity.epic: AppTheme.badgePurple,
      model.BadgeRarity.legendary: AppTheme.xpGold,
    };

    return Container(
      width: 90,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: earned
            ? AppTheme.surfaceCard
            : AppTheme.textHint.withOpacity(0.05),
        borderRadius: AppTheme.radiusMedium,
        border: earned
            ? Border.all(
                color: (rarityColors[badge.rarity] ?? AppTheme.textLight)
                    .withOpacity(0.3),
              )
            : null,
        boxShadow: earned ? AppTheme.cardShadow : null,
      ),
      child: Column(
        children: [
          Text(
            badge.icon,
            style: TextStyle(
              fontSize: 28,
              color: earned ? null : Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: earned ? AppTheme.textDark : AppTheme.textHint,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            badge.rarity.name.toUpperCase(),
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: earned
                  ? rarityColors[badge.rarity]
                  : AppTheme.textHint.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBadges() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
      ),
      child: const Center(
        child: Text(
          'Complete activities and challenges to earn badges!',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textLight,
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard(int currentStreak, int longestStreak) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.streakOrange.withOpacity(0.08),
            AppTheme.streakOrange.withOpacity(0.02),
          ],
        ),
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(
          color: AppTheme.streakOrange.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Streak Record',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Current: $currentStreak days',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.streakOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Best: $longestStreak days',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().signOut();
              Navigator.of(context).pushReplacementNamed('/login');
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }
}
