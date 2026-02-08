import 'package:equatable/equatable.dart';

// the different categories of activities users can log
enum ActivityCategory {
  transport,
  food,
  energy,
  shopping,
  digital,
}

// specific activity types within each category
// each type has a display name, its parent category, and the unit for measurement
enum ActivityType {
  // transport
  carTrip(
    label: 'Car Trip',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'car_km',
    icon: '🚗',
  ),
  busRide(
    label: 'Bus Ride',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'bus_km',
    icon: '🚌',
  ),
  trainJourney(
    label: 'Train Journey',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'train_km',
    icon: '🚆',
  ),
  flight(
    label: 'Flight',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'plane_km',
    icon: '✈️',
  ),
  cycling(
    label: 'Cycling',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'bicycle_km',
    icon: '🚴',
  ),
  walking(
    label: 'Walking',
    category: ActivityCategory.transport,
    unit: 'km',
    emissionKey: 'walk_km',
    icon: '🚶',
  ),

  // food
  beefMeal(
    label: 'Beef Meal',
    category: ActivityCategory.food,
    unit: 'meals',
    emissionKey: 'beef_meal',
    icon: '🥩',
  ),
  chickenMeal(
    label: 'Chicken Meal',
    category: ActivityCategory.food,
    unit: 'meals',
    emissionKey: 'chicken_meal',
    icon: '🍗',
  ),
  vegetarianMeal(
    label: 'Vegetarian Meal',
    category: ActivityCategory.food,
    unit: 'meals',
    emissionKey: 'vegetarian_meal',
    icon: '🥗',
  ),
  veganMeal(
    label: 'Vegan Meal',
    category: ActivityCategory.food,
    unit: 'meals',
    emissionKey: 'vegan_meal',
    icon: '🌱',
  ),

  // energy
  electricity(
    label: 'Electricity',
    category: ActivityCategory.energy,
    unit: 'kWh',
    emissionKey: 'electricity_kwh',
    icon: '⚡',
  ),
  naturalGas(
    label: 'Natural Gas',
    category: ActivityCategory.energy,
    unit: 'kWh',
    emissionKey: 'natural_gas_kwh',
    icon: '🔥',
  ),
  waterUsage(
    label: 'Water Usage',
    category: ActivityCategory.energy,
    unit: 'litres',
    emissionKey: 'water_litre',
    icon: '💧',
  ),

  // shopping
  clothing(
    label: 'Clothing Purchase',
    category: ActivityCategory.shopping,
    unit: 'items',
    emissionKey: 'clothing_item',
    icon: '👕',
  ),
  electronics(
    label: 'Electronics Purchase',
    category: ActivityCategory.shopping,
    unit: 'items',
    emissionKey: 'electronics_item',
    icon: '📱',
  ),

  // digital
  streaming(
    label: 'Video Streaming',
    category: ActivityCategory.shopping,
    unit: 'hours',
    emissionKey: 'streaming_hour',
    icon: '📺',
  );

  final String label;
  final ActivityCategory category;
  final String unit;
  final String emissionKey;
  final String icon;

  const ActivityType({
    required this.label,
    required this.category,
    required this.unit,
    required this.emissionKey,
    required this.icon,
  });
}

// a single logged activity entry
class Activity extends Equatable {
  final String id;
  final String userId;
  final ActivityType type;
  final double quantity;
  final double carbonKg; // calculated CO2 in kg
  final DateTime loggedAt;
  final String? note; // optional user note

  const Activity({
    required this.id,
    required this.userId,
    required this.type,
    required this.quantity,
    required this.carbonKg,
    required this.loggedAt,
    this.note,
  });

  // helper to get the category
  ActivityCategory get category => type.category;

  // helper to get a readable summary
  String get summary => '${type.icon} ${type.label} - ${quantity.toStringAsFixed(1)} ${type.unit}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'quantity': quantity,
      'carbonKg': carbonKg,
      'loggedAt': loggedAt.toIso8601String(),
      'note': note,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as String,
      userId: map['userId'] as String,
      type: ActivityType.values.firstWhere((t) => t.name == map['type']),
      quantity: (map['quantity'] as num).toDouble(),
      carbonKg: (map['carbonKg'] as num).toDouble(),
      loggedAt: DateTime.parse(map['loggedAt'] as String),
      note: map['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, userId, type, quantity, loggedAt];
}
