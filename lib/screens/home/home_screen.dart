import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/eco_tip.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activity_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/step_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';
import '../../widgets/carbon_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/xp_bar.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/challenge_card.dart';

// the main dashboard - first thing users see after logging in
// shows a summary of their carbon footprint, active challenges,
// streak info, and daily eco tip

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final activities = context.watch<ActivityProvider>();
    final challenges = context.watch<ChallengeProvider>();
    final stepProvider = context.watch<StepProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    final tip = EcoTipBank.getTipOfTheDay();
    final activeChallenges = challenges.activeChallenges;

    return Scaffold(
      body: RefreshIndicator(
        color: AppTheme.primaryTeal,
        onRefresh: () async {
          await activities.loadUserData(user.id);
          await challenges.loadData(user.id);
        },
        child: CustomScrollView(
          slivers: [
            // custom app bar with greeting
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.bgLight,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 20,
                    right: 20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Helpers.getGreeting(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.name.split(' ').first,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // streak badge
                      if (user.currentStreak > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.streakOrange.withOpacity(0.1),
                            borderRadius: AppTheme.radiusXL,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🔥', style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 4),
                              Text(
                                '${user.currentStreak} day streak',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.streakOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // main content
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // level progress bar
                  XpBar(
                    level: auth.userLevel,
                    levelName: auth.userLevelName,
                    progress: auth.levelProgress,
                    xpToNext: auth.xpToNext,
                    totalXp: user.totalXp,
                  ),
                  const SizedBox(height: 16),

                  // today's carbon footprint card
                  CarbonCard(
                    todayCarbon: activities.todayCarbon,
                    targetCarbon: AppConstants.dailyTargetGood,
                    rating: activities.todayRating,
                  ),
                  const SizedBox(height: 16),

                  // quick stats row
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Activities',
                          value: '${user.activitiesLogged}',
                          icon: Icons.list_alt_rounded,
                          iconColor: AppTheme.info,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          label: 'Challenges',
                          value: '${user.challengesCompleted}',
                          icon: Icons.emoji_events_outlined,
                          iconColor: AppTheme.xpGold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          label: 'CO\u2082 Saved',
                          value: Helpers.formatCarbon(user.totalCarbonSaved),
                          icon: Icons.eco_outlined,
                          iconColor: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // steps summary card
                  if (stepProvider.todayData != null)
                    _buildStepsSummary(stepProvider),
                  const SizedBox(height: 24),

                  // daily eco tip
                  _buildSectionHeader('Tip of the Day', icon: '💡'),
                  const SizedBox(height: 8),
                  _buildEcoTipCard(tip),
                  const SizedBox(height: 24),

                  // active challenges
                  if (activeChallenges.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Active Challenges',
                      icon: '🎯',
                      trailing: TextButton(
                        onPressed: () {
                          // navigate to challenges tab (index 2)
                          // this is handled by the main nav screen
                        },
                        child: const Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.primaryTeal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...activeChallenges.take(2).map((uc) {
                      final details = challenges.getChallengeDetails(uc.challengeId);
                      if (details == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ChallengeCard(
                          challenge: details,
                          userChallenge: uc,
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],

                  // recent activities
                  _buildSectionHeader('Recent Activity', icon: '📋'),
                  const SizedBox(height: 8),
                  if (activities.todayActivities.isEmpty)
                    _buildEmptyState(
                      'No activities logged today',
                      'Tap + to start tracking',
                    )
                  else
                    ...activities.todayActivities.take(5).map(
                          (a) => ActivityTile(activity: a),
                        ),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title,
      {String? icon, Widget? trailing}) {
    return Row(
      children: [
        if (icon != null) ...[
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildEcoTipCard(EcoTip tip) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentSand.withOpacity(0.15),
            AppTheme.accentWarm.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(
          color: AppTheme.accentSand.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(tip.icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tip.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tip.body,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textMedium,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsSummary(StepProvider stepProvider) {
    final today = stepProvider.todayData!;
    final progress = (today.progress as double).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // circular step progress
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  backgroundColor: AppTheme.primaryTeal.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    today.goalMet ? AppTheme.success : AppTheme.primaryTeal,
                  ),
                ),
                const Center(
                  child: Icon(
                    Icons.directions_walk,
                    size: 20,
                    color: AppTheme.primaryTeal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${today.steps} steps today',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  '${today.distanceKm.toStringAsFixed(1)} km walked · ${Helpers.formatCarbon(today.carbonSavedKg)} CO\u2082 saved',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          if (today.goalMet)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '✓ Goal',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.success,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(
          color: AppTheme.textHint.withOpacity(0.15),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMedium,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
