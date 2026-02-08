import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/activity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activity_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/activity_tile.dart';
import 'add_activity_screen.dart';

// carbon tracker screen - shows activity history and lets users log new ones
// activities are grouped by date for easier scanning

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  ActivityCategory? _filterCategory;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final activityProvider = context.watch<ActivityProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    // filter activities if a category is selected
    var activities = activityProvider.allActivities;
    if (_filterCategory != null) {
      activities =
          activities.where((a) => a.category == _filterCategory).toList();
    }

    // group by date for the section headers
    final grouped = Helpers.groupBy<String, Activity>(
      activities,
      (a) => Helpers.formatDateShort(a.loggedAt),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carbon Tracker'),
        actions: [
          // filter dropdown
          PopupMenuButton<ActivityCategory?>(
            icon: Icon(
              Icons.filter_list,
              color: _filterCategory != null
                  ? AppTheme.primaryTeal
                  : AppTheme.textLight,
            ),
            onSelected: (category) {
              setState(() => _filterCategory = category);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All Categories'),
              ),
              ...ActivityCategory.values.map(
                (cat) => PopupMenuItem(
                  value: cat,
                  child: Text(
                    cat.name[0].toUpperCase() + cat.name.substring(1),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: activities.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final dateLabel = grouped.keys.elementAt(index);
                final dayActivities = grouped[dateLabel]!;
                final dayTotal =
                    dayActivities.fold(0.0, (sum, a) => sum + a.carbonKg);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (index > 0) const SizedBox(height: 8),
                    // date header with daily total
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              Helpers.formatCarbon(dayTotal),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...dayActivities.map(
                      (activity) => ActivityTile(
                        activity: activity,
                        onDelete: () => _deleteActivity(activity),
                      ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddActivity(context),
        backgroundColor: AppTheme.primaryTeal,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Log Activity',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  void _openAddActivity(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddActivityScreen()),
    );
  }

  void _deleteActivity(Activity activity) {
    final activityProvider = context.read<ActivityProvider>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text('Remove "${activity.type.label}" from your log?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              activityProvider.deleteActivity(activity.id);
              Navigator.pop(ctx);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            const Text(
              'No activities yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start logging your daily activities to track your carbon footprint',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textLight,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
