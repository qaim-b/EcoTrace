import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activity_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';

// impact dashboard - shows charts and visualizations of user's carbon data
// this is the "data nerd" screen with pie charts, bar charts, and equivalents

class ImpactScreen extends StatelessWidget {
  const ImpactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final activities = context.watch<ActivityProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Impact'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // overall stats banner
            _buildOverallBanner(user.totalCarbonSaved, activities.totalCarbon),
            const SizedBox(height: 24),

            // carbon by category - pie chart
            _buildSectionTitle('Carbon by Category'),
            const SizedBox(height: 12),
            _buildCategoryChart(activities.categoryBreakdown),
            const SizedBox(height: 24),

            // weekly trend - bar chart
            _buildSectionTitle('Weekly Trend'),
            const SizedBox(height: 12),
            _buildWeeklyChart(activities.weeklyTotals),
            const SizedBox(height: 24),

            // daily activity - line-like display
            _buildSectionTitle('Last 14 Days'),
            const SizedBox(height: 12),
            _buildDailyChart(activities.dailyTotals),
            const SizedBox(height: 24),

            // impact equivalents
            _buildSectionTitle('What Your Savings Mean'),
            const SizedBox(height: 12),
            _buildEquivalents(user.totalCarbonSaved),
            const SizedBox(height: 24),

            // comparison to global average
            _buildSectionTitle('How You Compare'),
            const SizedBox(height: 12),
            _buildComparison(activities.totalCarbon, activities.allActivities.length),

            const SizedBox(height: 32),
          ],
        ),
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

  Widget _buildOverallBanner(double saved, double total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.oceanGradient,
        borderRadius: AppTheme.radiusLarge,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Carbon Tracked',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers.formatCarbon(total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.2),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated Savings',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Helpers.formatCarbon(saved),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(Map<String, double> breakdown) {
    if (breakdown.isEmpty) {
      return _buildNoDataCard();
    }

    final total = breakdown.values.fold(0.0, (a, b) => a + b);
    if (total == 0) return _buildNoDataCard();

    final categoryColors = {
      'transport': AppTheme.info,
      'food': AppTheme.success,
      'energy': AppTheme.warning,
      'shopping': AppTheme.badgePurple,
      'digital': AppTheme.secondaryBlue,
    };

    final categoryEmojis = {
      'transport': '🚗',
      'food': '🍽️',
      'energy': '⚡',
      'shopping': '🛍️',
      'digital': '📱',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // pie chart
          SizedBox(
            width: 120,
            height: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 24,
                sections: breakdown.entries.map((entry) {
                  final pct = entry.value / total;
                  return PieChartSectionData(
                    value: entry.value,
                    color: categoryColors[entry.key] ?? AppTheme.textLight,
                    radius: 36,
                    title: '${(pct * 100).round()}%',
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 20),
          // legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: breakdown.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: categoryColors[entry.key] ??
                              AppTheme.textLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${categoryEmojis[entry.key] ?? ''} ${entry.key}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMedium,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Helpers.formatCarbon(entry.value),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(List<double> weeklyTotals) {
    if (weeklyTotals.isEmpty) return _buildNoDataCard();

    final maxVal = weeklyTotals.reduce((a, b) => a > b ? a : b);
    final maxY = maxVal > 0 ? maxVal * 1.2 : 10.0;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toStringAsFixed(1)} kg',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final weekLabels = ['8w', '7w', '6w', '5w', '4w', '3w', '2w', '1w'];
                  final idx = value.toInt();
                  if (idx >= 0 && idx < weekLabels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        weekLabels[idx],
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.textLight,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: weeklyTotals.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value,
                  color: entry.key == weeklyTotals.length - 1
                      ? AppTheme.primaryTeal
                      : AppTheme.primaryTeal.withOpacity(0.4),
                  width: 16,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDailyChart(List<MapEntry<DateTime, double>> dailyTotals) {
    if (dailyTotals.isEmpty) return _buildNoDataCard();

    final maxVal = dailyTotals.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          // mini heatmap-like display
          Row(
            children: dailyTotals.map((entry) {
              final intensity = maxVal > 0 ? (entry.value / maxVal) : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Column(
                    children: [
                      Container(
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal
                              .withOpacity(0.1 + intensity * 0.8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.key.day}',
                        style: const TextStyle(
                          fontSize: 8,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          // legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Low',
                style: TextStyle(fontSize: 10, color: AppTheme.textLight),
              ),
              const SizedBox(width: 6),
              ...List.generate(5, (i) {
                return Container(
                  width: 14,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal
                        .withOpacity(0.1 + (i / 4) * 0.8),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
              const SizedBox(width: 6),
              const Text(
                'High',
                style: TextStyle(fontSize: 10, color: AppTheme.textLight),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEquivalents(double carbonSaved) {
    // fun equivalents to make the numbers tangible
    final equivalents = [
      (
        '🌳',
        'Trees equivalent',
        '${(carbonSaved / 21.77).toStringAsFixed(1)} trees for a year',
      ),
      (
        '🚗',
        'Driving avoided',
        '${(carbonSaved / 0.21).toStringAsFixed(0)} km not driven',
      ),
      (
        '💡',
        'Light bulbs',
        '${(carbonSaved / 0.042).toStringAsFixed(0)} hours of LED lighting saved',
      ),
      (
        '🍔',
        'Meals',
        '${(carbonSaved / 6.61).toStringAsFixed(0)} beef meals equivalent',
      ),
    ];

    return Column(
      children: equivalents.map((eq) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: AppTheme.radiusMedium,
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Text(eq.$1, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eq.$2,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),
                    Text(
                      eq.$3,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildComparison(double totalCarbon, int activityCount) {
    // rough estimate of daily average
    final daysTracked = activityCount > 0 ? (activityCount / 3).ceil() : 1;
    final dailyAvg = totalCarbon / daysTracked;
    final globalDailyAvg = AppConstants.yearlyAverageGlobal / 365;
    final percentage = ((dailyAvg / globalDailyAvg) * 100).round();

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
            children: [
              const Text('🌍', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'vs Global Average',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      'Your daily avg: ${Helpers.formatCarbon(dailyAvg)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: percentage <= 100
                      ? AppTheme.success.withOpacity(0.1)
                      : AppTheme.error.withOpacity(0.1),
                  borderRadius: AppTheme.radiusSmall,
                ),
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: percentage <= 100
                        ? AppTheme.success
                        : AppTheme.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // simple bar comparison
          Row(
            children: [
              const Text(
                'You',
                style: TextStyle(fontSize: 11, color: AppTheme.textLight),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (dailyAvg / globalDailyAvg).clamp(0.0, 1.0),
                    backgroundColor: AppTheme.textHint.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      percentage <= 100 ? AppTheme.success : AppTheme.error,
                    ),
                    minHeight: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                'Avg',
                style: TextStyle(fontSize: 11, color: AppTheme.textLight),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: 1.0,
                    backgroundColor: AppTheme.textHint.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.textHint.withOpacity(0.4),
                    ),
                    minHeight: 8,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
      ),
      child: const Center(
        child: Text(
          'No data yet - start logging activities!',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textLight,
          ),
        ),
      ),
    );
  }
}
