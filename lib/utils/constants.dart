// app-wide constants and configuration values
// keeping everything in one place so we dont have magic numbers everywhere

class AppConstants {
  AppConstants._(); // prevent instantiation

  static const String appName = 'EcoTrack';
  static const String appTagline = 'Small steps, big impact.';

  // gamification thresholds - xp needed to reach each level
  // used a fibonacci-ish progression so early levels feel fast
  // but higher levels take real commitment
  static const Map<int, int> levelThresholds = {
    1: 0,
    2: 100,
    3: 250,
    4: 500,
    5: 850,
    6: 1300,
    7: 1900,
    8: 2700,
    9: 3800,
    10: 5200,
  };

  // level names - nature themed progression
  static const Map<int, String> levelNames = {
    1: 'Seedling',
    2: 'Sprout',
    3: 'Sapling',
    4: 'Young Tree',
    5: 'Oak',
    6: 'Rainforest',
    7: 'Coral Reef',
    8: 'Ocean Current',
    9: 'Earth Guardian',
    10: 'Climate Champion',
  };

  // xp rewards for different actions
  static const int xpLogActivity = 15;
  static const int xpCompleteChallenge = 50;
  static const int xpDailyStreak = 10;
  static const int xpWeeklyGoal = 100;
  static const int xpFirstActivity = 25;

  // carbon emission factors (kg CO2 per unit)
  // sourced from EPA and carbon trust estimates
  static const Map<String, double> emissionFactors = {
    'car_km': 0.21,
    'bus_km': 0.089,
    'train_km': 0.041,
    'plane_km': 0.255,
    'bicycle_km': 0.0,
    'walk_km': 0.0,
    'beef_meal': 6.61,
    'chicken_meal': 3.35,
    'vegetarian_meal': 1.7,
    'vegan_meal': 0.9,
    'electricity_kwh': 0.42,
    'natural_gas_kwh': 0.18,
    'water_litre': 0.001,
    'clothing_item': 10.0,
    'electronics_item': 50.0,
    'streaming_hour': 0.036,
  };

  // category icons mapping (using material icon code points)
  static const Map<String, int> categoryIcons = {
    'transport': 0xe1d5,    // directions_car
    'food': 0xe56c,         // restaurant
    'energy': 0xe63e,       // bolt
    'shopping': 0xe59c,     // shopping_bag
    'digital': 0xe30a,      // devices
  };

  // average daily carbon footprint targets (kg CO2)
  static const double dailyTargetGood = 8.0;
  static const double dailyTargetOkay = 16.0;
  static const double dailyTargetBad = 27.0; // global avg is ~27kg/day
  static const double yearlyAverageGlobal = 10000.0; // ~10 tonnes per year

  // streak milestones for bonus xp
  static const List<int> streakMilestones = [3, 7, 14, 30, 60, 100, 365];

  // pagination
  static const int leaderboardPageSize = 20;
  static const int activityHistoryPageSize = 15;
}
