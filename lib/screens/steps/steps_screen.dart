import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../config/theme.dart';
import '../../providers/step_provider.dart';
import '../../utils/helpers.dart';

// step tracker screen - shows daily steps, progress toward goal,
// and how those steps translate to carbon savings
// integrates with device health apps (Apple Health / Google Fit)

class StepsScreen extends StatefulWidget {
  const StepsScreen({super.key});

  @override
  State<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends State<StepsScreen> {
  @override
  void initState() {
    super.initState();
    // load step data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StepProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stepProvider = context.watch<StepProvider>();
    final today = stepProvider.todayData;
    final weekly = stepProvider.weeklyData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Step Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 22),
            onPressed: () => _showGoalDialog(context, stepProvider),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 22),
            onPressed: () => stepProvider.refresh(),
          ),
        ],
      ),
      body: stepProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // today's step circle
                  if (today != null) _buildTodayCard(today),
                  const SizedBox(height: 20),

                  // carbon savings from walking
                  if (today != null) _buildCarbonSavings(today),
                  const SizedBox(height: 24),

                  // weekly breakdown
                  _buildSectionTitle('This Week'),
                  const SizedBox(height: 12),
                  _buildWeeklyChart(weekly),
                  const SizedBox(height: 20),

                  // weekly stats summary
                  _buildWeeklyStats(stepProvider),
                  const SizedBox(height: 24),

                  // health tip
                  _buildHealthTip(),

                  // integration note
                  const SizedBox(height: 20),
                  _buildIntegrationNote(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildTodayCard(dynamic today) {
    final progress = today.progress.clamp(0.0, 1.0) as double;
    final goalMet = today.goalMet as bool;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: goalMet
            ? const LinearGradient(
                colors: [Color(0xFF2E8B57), Color(0xFF3CB371)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : AppTheme.primaryGradient,
        borderRadius: AppTheme.radiusLarge,
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          if (goalMet)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: AppTheme.radiusXL,
              ),
              child: const Text(
                '🎉 Goal reached!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          CircularPercentIndicator(
            radius: 80,
            lineWidth: 10,
            percent: progress,
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.directions_walk, color: Colors.white, size: 24),
                const SizedBox(height: 4),
                Text(
                  _formatSteps(today.steps as int),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'of ${_formatSteps(today.goal as int)}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            progressColor: Colors.white,
            backgroundColor: Colors.white.withOpacity(0.15),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
            animationDuration: 1200,
          ),
          const SizedBox(height: 16),
          // stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat(
                '${today.distanceKm.toStringAsFixed(1)} km',
                'Distance',
              ),
              _buildMiniStat(
                '${today.caloriesBurned.toStringAsFixed(0)} kcal',
                'Calories',
              ),
              _buildMiniStat(
                '${(today.progress * 100).round()}%',
                'Progress',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildCarbonSavings(dynamic today) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.success.withOpacity(0.06),
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(color: AppTheme.success.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.1),
              borderRadius: AppTheme.radiusSmall,
            ),
            child: const Icon(Icons.eco, color: AppTheme.success, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Carbon Saved by Walking',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Helpers.formatCarbon(today.carbonSavedKg as double),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.success,
                  ),
                ),
                Text(
                  'vs driving the same ${today.distanceKm.toStringAsFixed(1)} km',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppTheme.textDark,
      ),
    );
  }

  Widget _buildWeeklyChart(List<dynamic> weekly) {
    if (weekly.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: AppTheme.radiusMedium,
        ),
        child: const Center(
          child: Text('No step data available yet'),
        ),
      );
    }

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: weekly.asMap().entries.map((entry) {
              final data = entry.value;
              final progress = (data.progress as double).clamp(0.0, 1.0);
              final goalMet = data.goalMet as bool;
              final dayIndex = (data.date as DateTime).weekday - 1;
              final label = dayLabels[dayIndex % 7];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      // step count
                      Text(
                        _formatStepsShort(data.steps as int),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // bar
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: goalMet
                                    ? AppTheme.success
                                    : AppTheme.primaryTeal,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // day label
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      // goal indicator
                      if (goalMet)
                        const Text('✓', style: TextStyle(fontSize: 10, color: AppTheme.success)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          // goal line indicator
          Row(
            children: [
              Container(
                width: 12,
                height: 2,
                color: AppTheme.success.withOpacity(0.5),
              ),
              const SizedBox(width: 4),
              Text(
                'Goal: ${_formatSteps(weekly.first.goal as int)} steps',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyStats(StepProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            '🚶',
            _formatSteps(provider.weeklyAvgSteps.round()),
            'Daily Avg',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatTile(
            '🎯',
            '${provider.daysGoalMet}/7',
            'Goals Met',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatTile(
            '🌿',
            '${provider.weeklyCarbonSaved.toStringAsFixed(1)} kg',
            'CO\u2082 Saved',
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentSand.withOpacity(0.1),
            AppTheme.accentWarm.withOpacity(0.05),
          ],
        ),
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(color: AppTheme.accentSand.withOpacity(0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💡', style: TextStyle(fontSize: 18)),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Walking Saves More Than You Think',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Every 10,000 steps replaces about 7.5 km of driving, saving ~1.6 kg of CO\u2082. Over a year of daily walking, thats the equivalent of planting 27 trees.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMedium,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntegrationNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.info.withOpacity(0.06),
        borderRadius: AppTheme.radiusMedium,
        border: Border.all(color: AppTheme.info.withOpacity(0.15)),
      ),
      child: const Row(
        children: [
          Icon(Icons.phone_iphone, color: AppTheme.info, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Connects to Apple Health (iOS) and Google Fit (Android) for real step data when health permissions are enabled.',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.info,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, StepProvider provider) {
    final controller = TextEditingController(text: '${provider.dailyGoal}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
        title: const Text('Set Daily Step Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Steps per day',
                suffixText: 'steps',
              ),
            ),
            const SizedBox(height: 12),
            // quick presets
            Wrap(
              spacing: 8,
              children: [5000, 8000, 10000, 15000].map((goal) {
                return ActionChip(
                  label: Text(_formatSteps(goal)),
                  onPressed: () => controller.text = '$goal',
                  backgroundColor: AppTheme.primaryTeal.withOpacity(0.08),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryTeal,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final goal = int.tryParse(controller.text);
              if (goal != null && goal > 0) {
                provider.setGoal(goal);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // format large step counts with comma separators
  String _formatSteps(int steps) {
    if (steps >= 1000) {
      return '${(steps / 1000).toStringAsFixed(1)}k';
    }
    return '$steps';
  }

  String _formatStepsShort(int steps) {
    if (steps >= 1000) {
      return '${(steps / 1000).toStringAsFixed(0)}k';
    }
    return '$steps';
  }
}
