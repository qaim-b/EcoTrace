import 'package:uuid/uuid.dart';
import '../models/activity.dart';
import '../utils/constants.dart';

// handles all activity logging, retrieval, and carbon calculations
// mock implementation keeps everything in memory

class ActivityService {
  // stores activities keyed by date string for fast day-based lookups
  // HashMap under the hood - O(1) average lookup by date
  final Map<String, List<Activity>> _activitiesByDate = {};
  final List<Activity> _allActivities = [];

  ActivityService() {
    _seedSampleActivities();
  }

  // pre-populate some data so the app isn't empty on first launch
  void _seedSampleActivities() {
    final now = DateTime.now();
    const userId = 'demo-user-001';

    final sampleData = [
      // today
      _createActivity(userId, ActivityType.busRide, 12.0, now),
      _createActivity(userId, ActivityType.vegetarianMeal, 2.0, now),
      _createActivity(userId, ActivityType.electricity, 4.5, now),
      // yesterday
      _createActivity(userId, ActivityType.carTrip, 25.0, now.subtract(const Duration(days: 1))),
      _createActivity(userId, ActivityType.chickenMeal, 1.0, now.subtract(const Duration(days: 1))),
      _createActivity(userId, ActivityType.veganMeal, 2.0, now.subtract(const Duration(days: 1))),
      // 2 days ago
      _createActivity(userId, ActivityType.cycling, 8.0, now.subtract(const Duration(days: 2))),
      _createActivity(userId, ActivityType.vegetarianMeal, 3.0, now.subtract(const Duration(days: 2))),
      _createActivity(userId, ActivityType.streaming, 3.0, now.subtract(const Duration(days: 2))),
      // 3 days ago
      _createActivity(userId, ActivityType.trainJourney, 45.0, now.subtract(const Duration(days: 3))),
      _createActivity(userId, ActivityType.beefMeal, 1.0, now.subtract(const Duration(days: 3))),
      _createActivity(userId, ActivityType.naturalGas, 8.0, now.subtract(const Duration(days: 3))),
      // 5 days ago
      _createActivity(userId, ActivityType.walking, 3.0, now.subtract(const Duration(days: 5))),
      _createActivity(userId, ActivityType.veganMeal, 3.0, now.subtract(const Duration(days: 5))),
      _createActivity(userId, ActivityType.waterUsage, 120.0, now.subtract(const Duration(days: 5))),
      // a week ago
      _createActivity(userId, ActivityType.carTrip, 40.0, now.subtract(const Duration(days: 7))),
      _createActivity(userId, ActivityType.clothing, 2.0, now.subtract(const Duration(days: 7))),
    ];

    for (final activity in sampleData) {
      _addToStore(activity);
    }
  }

  Activity _createActivity(
    String userId,
    ActivityType type,
    double quantity,
    DateTime date,
  ) {
    final factor = AppConstants.emissionFactors[type.emissionKey] ?? 0;
    return Activity(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      quantity: quantity,
      carbonKg: quantity * factor,
      loggedAt: date,
    );
  }

  void _addToStore(Activity activity) {
    _allActivities.add(activity);
    final dateKey = _dateKey(activity.loggedAt);
    _activitiesByDate.putIfAbsent(dateKey, () => []);
    _activitiesByDate[dateKey]!.add(activity);
  }

  // date key format for the hashmap
  String _dateKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  // log a new activity and calculate its carbon footprint
  Future<Activity> logActivity({
    required String userId,
    required ActivityType type,
    required double quantity,
    String? note,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final factor = AppConstants.emissionFactors[type.emissionKey] ?? 0;
    final carbonKg = quantity * factor;

    final activity = Activity(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      quantity: quantity,
      carbonKg: carbonKg,
      loggedAt: DateTime.now(),
      note: note,
    );

    _addToStore(activity);
    return activity;
  }

  // get activities for a specific day
  Future<List<Activity>> getActivitiesForDate(
      String userId, DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final key = _dateKey(date);
    final dayActivities = _activitiesByDate[key] ?? [];
    return dayActivities.where((a) => a.userId == userId).toList();
  }

  // get all activities for a user, sorted newest first
  Future<List<Activity>> getAllActivities(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final userActivities = _allActivities
        .where((a) => a.userId == userId)
        .toList()
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    return userActivities;
  }

  // total carbon footprint for today
  Future<double> getTodayCarbon(String userId) async {
    final todayActivities = await getActivitiesForDate(userId, DateTime.now());
    return todayActivities.fold<double>(
      0.0,
    (sum, a) => sum + (a.carbonKg as num).toDouble(),
  );

  }

  // carbon breakdown by category for a given date range
  // returns a map like {'transport': 12.5, 'food': 8.3, ...}
  Future<Map<String, double>> getCarbonByCategory(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final filtered = _allActivities.where((a) {
      if (a.userId != userId) return false;
      if (from != null && a.loggedAt.isBefore(from)) return false;
      if (to != null && a.loggedAt.isAfter(to)) return false;
      return true;
    });

    final Map<String, double> breakdown = {};
    for (final activity in filtered) {
      final category = activity.category.name;
      breakdown[category] = (breakdown[category] ?? 0) + activity.carbonKg;
    }
    return breakdown;
  }

  // weekly carbon totals for the last N weeks (used for charts)
  Future<List<double>> getWeeklyTotals(String userId, int weeks) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final now = DateTime.now();
    final totals = <double>[];

    for (int i = weeks - 1; i >= 0; i--) {
      final weekStart = now.subtract(Duration(days: (i + 1) * 7));
      final weekEnd = now.subtract(Duration(days: i * 7));

      double weekTotal = 0;
      for (final activity in _allActivities) {
        if (activity.userId != userId) continue;
        if (activity.loggedAt.isAfter(weekStart) &&
            activity.loggedAt.isBefore(weekEnd)) {
          weekTotal += activity.carbonKg;
        }
      }
      totals.add(weekTotal);
    }
    return totals;
  }

  // daily totals for the last N days
  Future<List<MapEntry<DateTime, double>>> getDailyTotals(
      String userId, int days) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];

    for (int i = days - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: i));
      final key = _dateKey(date);
      final dayActivities = (_activitiesByDate[key] ?? [])
          .where((a) => a.userId == userId);
      final total = dayActivities.fold(0.0, (sum, a) => sum + a.carbonKg);
      result.add(MapEntry(date, total));
    }
    return result;
  }

  // delete an activity
  Future<void> deleteActivity(String activityId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _allActivities.removeWhere((a) => a.id == activityId);
    for (final list in _activitiesByDate.values) {
      list.removeWhere((a) => a.id == activityId);
    }
  }
}
