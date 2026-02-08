import 'package:flutter/material.dart';
import '../models/step_data.dart';
import '../services/step_service.dart';

// state management for step tracking feature
// holds today's step data and weekly history

class StepProvider extends ChangeNotifier {
  final StepService _service;

  StepData? _todayData;
  List<StepData> _weeklyData = [];
  bool _isLoading = false;
  String? _error;

  StepProvider({StepService? service})
      : _service = service ?? MockStepService();

  StepData? get todayData => _todayData;
  List<StepData> get weeklyData => _weeklyData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get dailyGoal => _service.dailyGoal;

  // weekly averages for the stats
  double get weeklyAvgSteps {
    if (_weeklyData.isEmpty) return 0;
    final total = _weeklyData.fold(0, (sum, d) => sum + d.steps);
    return total / _weeklyData.length;
  }

  double get weeklyCarbonSaved {
    return _weeklyData.fold(0.0, (sum, d) => sum + d.carbonSavedKg);
  }

  int get daysGoalMet {
    return _weeklyData.where((d) => d.goalMet).length;
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todayData = await _service.getTodaySteps();
      _weeklyData = await _service.getWeeklySteps();
      _error = null;
    } catch (e) {
      _error = 'Failed to load step data';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setGoal(int steps) async {
    await _service.setDailyGoal(steps);
    await loadData(); // reload with new goal
  }

  Future<void> refresh() async {
    try {
      _todayData = await _service.getTodaySteps();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to refresh';
      notifyListeners();
    }
  }
}
