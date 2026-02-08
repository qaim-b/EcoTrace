import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';
import '../utils/constants.dart';

// state management for the carbon tracking feature
// handles activity logging, stats, and history

class ActivityProvider extends ChangeNotifier {
  final ActivityService _service;

  List<Activity> _todayActivities = [];
  List<Activity> _allActivities = [];
  Map<String, double> _categoryBreakdown = {};
  List<double> _weeklyTotals = [];
  List<MapEntry<DateTime, double>> _dailyTotals = [];
  double _todayCarbon = 0;
  bool _isLoading = false;
  String? _error;

  ActivityProvider({ActivityService? service})
      : _service = service ?? ActivityService();

  // getters
  List<Activity> get todayActivities => _todayActivities;
  List<Activity> get allActivities => _allActivities;
  Map<String, double> get categoryBreakdown => _categoryBreakdown;
  List<double> get weeklyTotals => _weeklyTotals;
  List<MapEntry<DateTime, double>> get dailyTotals => _dailyTotals;
  double get todayCarbon => _todayCarbon;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // how today's carbon compares to the target
  double get todayProgress {
    if (AppConstants.dailyTargetGood == 0) return 0;
    return (_todayCarbon / AppConstants.dailyTargetGood).clamp(0.0, 2.0);
  }

  // text rating for today's footprint
  String get todayRating {
    if (_todayCarbon <= AppConstants.dailyTargetGood) return 'Great';
    if (_todayCarbon <= AppConstants.dailyTargetOkay) return 'Okay';
    return 'High';
  }

  // total carbon from all logged activities
  double get totalCarbon {
    return _allActivities.fold(0.0, (sum, a) => sum + a.carbonKg);
  }

  // load everything for a user - called after login
  Future<void> loadUserData(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // fetch all the data we need in parallel-ish
      // (still sequential because of the mock delays, but structured for real async)
      _todayActivities =
          await _service.getActivitiesForDate(userId, DateTime.now());
      _allActivities = await _service.getAllActivities(userId);
      _todayCarbon = await _service.getTodayCarbon(userId);

      final now = DateTime.now();
      _categoryBreakdown = await _service.getCarbonByCategory(
        userId,
        from: now.subtract(const Duration(days: 30)),
      );
      _weeklyTotals = await _service.getWeeklyTotals(userId, 8);
      _dailyTotals = await _service.getDailyTotals(userId, 14);

      _error = null;
    } catch (e) {
      _error = 'Failed to load activity data';
    }

    _isLoading = false;
    notifyListeners();
  }

  // log a new activity - returns the xp earned
  Future<int> logActivity({
    required String userId,
    required ActivityType type,
    required double quantity,
    String? note,
  }) async {
    try {
      final activity = await _service.logActivity(
        userId: userId,
        type: type,
        quantity: quantity,
        note: note,
      );

      // update local state immediately
      _todayActivities.insert(0, activity);
      _allActivities.insert(0, activity);
      _todayCarbon += activity.carbonKg;

      // update category breakdown
      final cat = activity.category.name;
      _categoryBreakdown[cat] =
          (_categoryBreakdown[cat] ?? 0) + activity.carbonKg;

      notifyListeners();

      // return xp earned
      return AppConstants.xpLogActivity;
    } catch (e) {
      _error = 'Failed to log activity';
      notifyListeners();
      return 0;
    }
  }

  // delete an activity
  Future<void> deleteActivity(String activityId) async {
    try {
      await _service.deleteActivity(activityId);

      // find and remove from local lists
      final activity = _allActivities.firstWhere((a) => a.id == activityId);
      _allActivities.removeWhere((a) => a.id == activityId);
      _todayActivities.removeWhere((a) => a.id == activityId);
      _todayCarbon -= activity.carbonKg;

      final cat = activity.category.name;
      _categoryBreakdown[cat] =
          (_categoryBreakdown[cat] ?? 0) - activity.carbonKg;

      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete activity';
      notifyListeners();
    }
  }

  // refresh just today's data
  Future<void> refreshToday(String userId) async {
    _todayActivities =
        await _service.getActivitiesForDate(userId, DateTime.now());
    _todayCarbon = await _service.getTodayCarbon(userId);
    notifyListeners();
  }
}
