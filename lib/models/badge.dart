// badges are earned by hitting certain milestones
// they show up on the profile and serve as long-term motivation

class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final BadgeRarity rarity;
  final BadgeRequirement requirement;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.rarity,
    required this.requirement,
  });
}

enum BadgeRarity { common, uncommon, rare, epic, legendary }

// used to check if a user qualifies for a badge
// this is essentially a strategy pattern - each badge has its own criteria
class BadgeRequirement {
  final String type; // 'streak', 'activities', 'challenges', 'carbon_saved', 'level'
  final int threshold;

  const BadgeRequirement({
    required this.type,
    required this.threshold,
  });

  // checks if the user meets this badge's requirement
  bool isMet({
    int streak = 0,
    int activitiesLogged = 0,
    int challengesCompleted = 0,
    double carbonSaved = 0,
    int level = 1,
  }) {
    switch (type) {
      case 'streak':
        return streak >= threshold;
      case 'activities':
        return activitiesLogged >= threshold;
      case 'challenges':
        return challengesCompleted >= threshold;
      case 'carbon_saved':
        return carbonSaved >= threshold;
      case 'level':
        return level >= threshold;
      default:
        return false;
    }
  }
}

// all the badges in the app - defined as constants
// could move this to a database later but for now its fine here
class BadgeRepository {
  static const List<Badge> allBadges = [
    // streak badges
    Badge(
      id: 'streak_3',
      name: 'Getting Started',
      description: 'Log activities for 3 days in a row',
      icon: '🌱',
      rarity: BadgeRarity.common,
      requirement: BadgeRequirement(type: 'streak', threshold: 3),
    ),
    Badge(
      id: 'streak_7',
      name: 'Week Warrior',
      description: 'Maintain a 7-day logging streak',
      icon: '🌿',
      rarity: BadgeRarity.common,
      requirement: BadgeRequirement(type: 'streak', threshold: 7),
    ),
    Badge(
      id: 'streak_30',
      name: 'Monthly Devotee',
      description: '30 days of consistent tracking',
      icon: '🌳',
      rarity: BadgeRarity.uncommon,
      requirement: BadgeRequirement(type: 'streak', threshold: 30),
    ),
    Badge(
      id: 'streak_100',
      name: 'Century Club',
      description: '100-day streak! Incredible dedication',
      icon: '🏔️',
      rarity: BadgeRarity.rare,
      requirement: BadgeRequirement(type: 'streak', threshold: 100),
    ),
    Badge(
      id: 'streak_365',
      name: 'Year of Green',
      description: 'A full year of daily tracking',
      icon: '🌍',
      rarity: BadgeRarity.legendary,
      requirement: BadgeRequirement(type: 'streak', threshold: 365),
    ),

    // activity count badges
    Badge(
      id: 'activities_10',
      name: 'First Steps',
      description: 'Log your first 10 activities',
      icon: '👣',
      rarity: BadgeRarity.common,
      requirement: BadgeRequirement(type: 'activities', threshold: 10),
    ),
    Badge(
      id: 'activities_50',
      name: 'Tracker Pro',
      description: '50 activities logged',
      icon: '📊',
      rarity: BadgeRarity.uncommon,
      requirement: BadgeRequirement(type: 'activities', threshold: 50),
    ),
    Badge(
      id: 'activities_200',
      name: 'Data Enthusiast',
      description: '200 activities tracked and counting',
      icon: '🔬',
      rarity: BadgeRarity.rare,
      requirement: BadgeRequirement(type: 'activities', threshold: 200),
    ),

    // challenge badges
    Badge(
      id: 'challenges_1',
      name: 'Challenge Accepted',
      description: 'Complete your first eco challenge',
      icon: '✅',
      rarity: BadgeRarity.common,
      requirement: BadgeRequirement(type: 'challenges', threshold: 1),
    ),
    Badge(
      id: 'challenges_10',
      name: 'Eco Warrior',
      description: 'Complete 10 eco challenges',
      icon: '⚔️',
      rarity: BadgeRarity.uncommon,
      requirement: BadgeRequirement(type: 'challenges', threshold: 10),
    ),
    Badge(
      id: 'challenges_25',
      name: 'Planet Defender',
      description: 'Complete 25 eco challenges',
      icon: '🛡️',
      rarity: BadgeRarity.rare,
      requirement: BadgeRequirement(type: 'challenges', threshold: 25),
    ),

    // carbon saved badges (in kg)
    Badge(
      id: 'carbon_100',
      name: 'Carbon Cutter',
      description: 'Save 100 kg of CO2 emissions',
      icon: '✂️',
      rarity: BadgeRarity.uncommon,
      requirement: BadgeRequirement(type: 'carbon_saved', threshold: 100),
    ),
    Badge(
      id: 'carbon_500',
      name: 'Green Machine',
      description: 'Save 500 kg of CO2 emissions',
      icon: '♻️',
      rarity: BadgeRarity.rare,
      requirement: BadgeRequirement(type: 'carbon_saved', threshold: 500),
    ),
    Badge(
      id: 'carbon_1000',
      name: 'Climate Hero',
      description: 'Save 1 tonne of CO2! Thats huge!',
      icon: '🦸',
      rarity: BadgeRarity.epic,
      requirement: BadgeRequirement(type: 'carbon_saved', threshold: 1000),
    ),

    // level badges
    Badge(
      id: 'level_5',
      name: 'Growing Strong',
      description: 'Reach level 5',
      icon: '🌲',
      rarity: BadgeRarity.uncommon,
      requirement: BadgeRequirement(type: 'level', threshold: 5),
    ),
    Badge(
      id: 'level_10',
      name: 'Climate Champion',
      description: 'Reach the maximum level',
      icon: '👑',
      rarity: BadgeRarity.legendary,
      requirement: BadgeRequirement(type: 'level', threshold: 10),
    ),
  ];

  // look up a badge by id - uses a map for O(1) lookup
  static final Map<String, Badge> _badgeMap = {
    for (final badge in allBadges) badge.id: badge
  };

  static Badge? getBadge(String id) => _badgeMap[id];

  // check which new badges a user has earned
  // compares against their current badge list and returns newly earned ones
  static List<Badge> checkNewBadges({
    required List<String> currentBadgeIds,
    required int streak,
    required int activitiesLogged,
    required int challengesCompleted,
    required double carbonSaved,
    required int level,
  }) {
    final newBadges = <Badge>[];
    for (final badge in allBadges) {
      if (currentBadgeIds.contains(badge.id)) continue;
      if (badge.requirement.isMet(
        streak: streak,
        activitiesLogged: activitiesLogged,
        challengesCompleted: challengesCompleted,
        carbonSaved: carbonSaved,
        level: level,
      )) {
        newBadges.add(badge);
      }
    }
    return newBadges;
  }
}
