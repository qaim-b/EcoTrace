import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/challenge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/challenge_card.dart';
import '../../widgets/custom_button.dart';

// eco challenges screen - browse, start, and track challenges
// has tabs for available, active, and completed challenges

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _categories = ['all', 'transport', 'food', 'energy', 'shopping', 'digital'];
  final _categoryLabels = {
    'all': 'All',
    'transport': '🚗 Transport',
    'food': '🍽️ Food',
    'energy': '⚡ Energy',
    'shopping': '🛍️ Shopping',
    'digital': '📱 Digital',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final challengeProvider = context.watch<ChallengeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eco Challenges'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryTeal,
          unselectedLabelColor: AppTheme.textLight,
          indicatorColor: AppTheme.primaryTeal,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Available'),
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAvailableTab(challengeProvider),
          _buildActiveTab(challengeProvider),
          _buildCompletedTab(challengeProvider),
        ],
      ),
    );
  }

  Widget _buildAvailableTab(ChallengeProvider provider) {
    final challenges = provider.filteredChallenges;

    return Column(
      children: [
        // category filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: _categories.map((cat) {
              final isSelected = provider.selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(_categoryLabels[cat] ?? cat),
                  selected: isSelected,
                  onSelected: (_) => provider.setCategory(cat),
                  selectedColor: AppTheme.primaryTeal.withOpacity(0.15),
                  checkmarkColor: AppTheme.primaryTeal,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppTheme.primaryTeal : AppTheme.textMedium,
                  ),
                  backgroundColor: AppTheme.surfaceCard,
                  side: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryTeal.withOpacity(0.3)
                        : AppTheme.textHint.withOpacity(0.2),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // challenge list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: challenges.length,
            itemBuilder: (context, index) {
              final challenge = challenges[index];
              final status = provider.getStatusForChallenge(challenge.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChallengeCard(
                  challenge: challenge,
                  onTap: () => _showChallengeDetail(challenge, status),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTab(ChallengeProvider provider) {
    final activeChallenges = provider.activeChallenges;

    if (activeChallenges.isEmpty) {
      return _buildEmptyTab(
        '🎯',
        'No active challenges',
        'Browse available challenges to get started!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: activeChallenges.length,
      itemBuilder: (context, index) {
        final uc = activeChallenges[index];
        final details = provider.getChallengeDetails(uc.challengeId);
        if (details == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildActiveCard(details, uc, provider),
        );
      },
    );
  }

  Widget _buildActiveCard(
    Challenge challenge,
    UserChallenge userChallenge,
    ChallengeProvider provider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Row(
            children: [
              Text(challenge.icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  challenge.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.xpGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${challenge.xpReward} XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.xpGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // progress
          Text(
            '${userChallenge.progress}% complete',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMedium,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: userChallenge.progress / 100,
              backgroundColor: AppTheme.primaryTeal.withOpacity(0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.primaryTeal),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 14),

          // steps checklist
          ...List.generate(challenge.steps.length, (i) {
            final done = i < userChallenge.stepsCompleted.length
                ? userChallenge.stepsCompleted[i]
                : false;

            return GestureDetector(
              onTap: () async {
                final auth = context.read<AuthProvider>();
                final xp = await provider.toggleStep(userChallenge.id, i);
                if (xp > 0 && mounted) {
                  auth.addXp(xp);
                  auth.incrementChallenges();
                  auth.addCarbonSaved(challenge.carbonSavingKg);
                  auth.checkForNewBadges();
                  Helpers.showSnackBar(
                    context,
                    'Challenge completed! +$xp XP 🎉',
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color:
                          done ? AppTheme.success : AppTheme.textHint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        challenge.steps[i],
                        style: TextStyle(
                          fontSize: 13,
                          color: done
                              ? AppTheme.textLight
                              : AppTheme.textDark,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCompletedTab(ChallengeProvider provider) {
    final completed = provider.completedChallenges;

    if (completed.isEmpty) {
      return _buildEmptyTab(
        '🏆',
        'No completed challenges yet',
        'Start a challenge and work toward your first completion!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: completed.length,
      itemBuilder: (context, index) {
        final uc = completed[index];
        final details = provider.getChallengeDetails(uc.challengeId);
        if (details == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ChallengeCard(
            challenge: details,
            userChallenge: uc,
          ),
        );
      },
    );
  }

  void _showChallengeDetail(Challenge challenge, ChallengeStatus status) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.bgWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textHint.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // icon and title
            Row(
              children: [
                Text(challenge.icon, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Row(
                        children: [
                          _buildChipLabel(
                            challenge.difficultyLabel,
                            _getDiffColor(challenge.difficulty),
                          ),
                          const SizedBox(width: 6),
                          _buildChipLabel(
                            '${challenge.xpReward} XP',
                            AppTheme.xpGold,
                          ),
                          const SizedBox(width: 6),
                          _buildChipLabel(
                            '${challenge.durationDays} days',
                            AppTheme.textLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              challenge.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textMedium,
                height: 1.5,
              ),
            ),

            if (challenge.carbonSavingKg > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.08),
                  borderRadius: AppTheme.radiusSmall,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.eco, color: AppTheme.success, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Saves ~${Helpers.formatCarbon(challenge.carbonSavingKg)} CO\u2082',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (challenge.steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Steps',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              ...challenge.steps.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryTeal,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],

            const SizedBox(height: 20),

            if (status == ChallengeStatus.available)
              CustomButton(
                label: 'Start Challenge',
                onPressed: () {
                  final auth = context.read<AuthProvider>();
                  final provider = context.read<ChallengeProvider>();
                  provider.startChallenge(auth.user!.id, challenge.id);
                  Navigator.pop(ctx);
                  _tabController.animateTo(1); // switch to Active tab
                  Helpers.showSnackBar(context, 'Challenge started! Good luck! 💪');
                },
                icon: Icons.play_arrow,
              )
            else if (status == ChallengeStatus.inProgress)
              CustomButton(
                label: 'Already in Progress',
                onPressed: () {
                  Navigator.pop(ctx);
                  _tabController.animateTo(1);
                },
                isOutlined: true,
              )
            else if (status == ChallengeStatus.completed)
              CustomButton(
                label: 'Already Completed ✓',
                onPressed: null,
                backgroundColor: AppTheme.success,
              ),

            SizedBox(height: MediaQuery.of(ctx).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  Widget _buildChipLabel(String text, Color color) {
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

  Color _getDiffColor(ChallengeDifficulty d) {
    switch (d) {
      case ChallengeDifficulty.easy:
        return AppTheme.success;
      case ChallengeDifficulty.medium:
        return AppTheme.warning;
      case ChallengeDifficulty.hard:
        return AppTheme.error;
    }
  }

  Widget _buildEmptyTab(String emoji, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
