// tracks daily step counts and compares against goals
// walking more = less driving = lower carbon footprint

class StepData {
  final DateTime date;
  final int steps;
  final int goal;
  final double caloriesBurned;

  StepData({
    required this.date,
    required this.steps,
    this.goal = 10000,
    double? caloriesBurned,
  }) : caloriesBurned = caloriesBurned ?? _estimateCalories(steps);

  // rough calorie estimate based on step count
  // assuming ~0.04 calories per step for average person
  static double _estimateCalories(int steps) {
    return steps * 0.04;
  }

  double get progress => goal > 0 ? (steps / goal).clamp(0.0, 1.5) : 0;
  bool get goalMet => steps >= goal;

  // how much CO2 was saved by walking instead of driving
  // assumes avg step length of 0.75m and car emission of 0.21 kg/km
  double get carbonSavedKg {
    final kmWalked = steps * 0.00075; // steps to km
    return kmWalked * 0.21; // what driving the same distance would cost
  }

  // how many km the user walked
  double get distanceKm => steps * 0.00075;

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'steps': steps,
      'goal': goal,
      'caloriesBurned': caloriesBurned,
    };
  }

  factory StepData.fromMap(Map<String, dynamic> map) {
    return StepData(
      date: DateTime.parse(map['date'] as String),
      steps: map['steps'] as int,
      goal: map['goal'] as int? ?? 10000,
      caloriesBurned: (map['caloriesBurned'] as num?)?.toDouble(),
    );
  }
}
