import 'dart:math';
import '../models/step_data.dart';

// step tracking service
// in production: integrates with Apple Health (iOS) and Google Fit (Android)
// via the health package. for now uses mock data so the app works without
// the actual health permissions being set up yet.
//
// to connect to real device health data, add the "health" package to pubspec
// and swap this with a real implementation using HealthFactory

abstract class StepService {
  Future<StepData> getTodaySteps();
  Future<List<StepData>> getWeeklySteps();
  Future<void> setDailyGoal(int steps);
  int get dailyGoal;
}

class MockStepService implements StepService {
  int _dailyGoal = 10000;
  List<StepData>? _cachedWeekData;

  @override
  int get dailyGoal => _dailyGoal;

  @override
  Future<void> setDailyGoal(int steps) async {
    _dailyGoal = steps;
    _cachedWeekData = null; // invalidate cache
  }

  @override
  Future<StepData> getTodaySteps() async {
    await Future.delayed(const Duration(milliseconds: 200));

    // simulate a realistic step count for today based on current time
    // more steps as the day goes on
    final now = DateTime.now();
    final hourProgress = now.hour / 24.0;
    final baseSteps = (_dailyGoal * 0.8 * hourProgress).round();
    // add some randomness so it feels real
    final variance = Random(now.day).nextInt(2000) - 1000;
    final steps = (baseSteps + variance).clamp(0, 30000);

    return StepData(
      date: now,
      steps: steps,
      goal: _dailyGoal,
    );
  }

  @override
  Future<List<StepData>> getWeeklySteps() async {
    if (_cachedWeekData != null) return _cachedWeekData!;

    await Future.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    final rng = Random(now.year * 1000 + now.month * 100 + now.day);

    _cachedWeekData = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      // past days get a full day of steps
      // today gets partial (handled by getTodaySteps)
      final isToday = i == 6;

      int steps;
      if (isToday) {
        final hourProgress = now.hour / 24.0;
        steps = (_dailyGoal * 0.8 * hourProgress).round();
      } else {
        // most days people hit 60-120% of their goal
        final factor = 0.6 + rng.nextDouble() * 0.7;
        steps = (_dailyGoal * factor).round();
      }

      return StepData(
        date: date,
        steps: steps,
        goal: _dailyGoal,
      );
    });

    return _cachedWeekData!;
  }
}

// TODO: real implementation using health package
// class HealthStepService implements StepService {
//   final HealthFactory _health = HealthFactory();
//
//   Future<void> requestPermissions() async {
//     final types = [HealthDataType.STEPS];
//     await _health.requestAuthorization(types);
//   }
//
//   @override
//   Future<StepData> getTodaySteps() async {
//     final now = DateTime.now();
//     final midnight = DateTime(now.year, now.month, now.day);
//     final steps = await _health.getTotalStepsInInterval(midnight, now);
//     return StepData(date: now, steps: steps ?? 0, goal: dailyGoal);
//   }
// }
