import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/activity.dart';
import '../utils/helpers.dart';

// list tile for showing a single logged activity
// used in the tracker history and on the home dashboard recent list

class ActivityTile extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onDelete;
  final bool showDate;

  const ActivityTile({
    super.key,
    required this.activity,
    this.onDelete,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: AppTheme.radiusMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // category icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getCategoryColor().withOpacity(0.1),
              borderRadius: AppTheme.radiusSmall,
            ),
            child: Center(
              child: Text(
                activity.type.icon,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // activity details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.type.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${activity.quantity.toStringAsFixed(1)} ${activity.type.unit}'
                  '${showDate ? ' · ${Helpers.formatDateShort(activity.loggedAt)}' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          // carbon amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Helpers.formatCarbon(activity.carbonKg),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: activity.carbonKg == 0
                      ? AppTheme.success
                      : AppTheme.textDark,
                ),
              ),
              Text(
                'CO\u2082',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                ),
              ),
            ],
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                Icons.close,
                size: 16,
                color: AppTheme.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getCategoryColor() {
    switch (activity.category) {
      case ActivityCategory.transport:
        return AppTheme.info;
      case ActivityCategory.food:
        return AppTheme.success;
      case ActivityCategory.energy:
        return AppTheme.warning;
      case ActivityCategory.shopping:
        return AppTheme.badgePurple;
      case ActivityCategory.digital:
        return AppTheme.secondaryBlue;
    }
  }
}
