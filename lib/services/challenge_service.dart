import 'package:uuid/uuid.dart';
import '../models/challenge.dart';

// handles eco challenges - fetching available challenges,
// tracking user progress, completing them etc.

class ChallengeService {
  final List<UserChallenge> _userChallenges = [];

  ChallengeService() {
    _seedUserChallenges();
  }

  // all available challenges in the app
  // in production these would come from firestore
  static final List<Challenge> availableChallenges = [
    // daily challenges
    const Challenge(
      id: 'ch_1',
      title: 'Walk Instead of Drive',
      description: 'Choose walking for any trip under 2 km today. Your legs will thank you and so will the planet.',
      icon: '🚶',
      difficulty: ChallengeDifficulty.easy,
      xpReward: 30,
      durationDays: 1,
      category: 'transport',
      steps: [
        'Identify a trip under 2 km you would normally drive',
        'Walk there instead',
        'Log it in the carbon tracker',
      ],
      carbonSavingKg: 0.42,
    ),
    const Challenge(
      id: 'ch_2',
      title: 'Meatless Day',
      description: 'Go a full day without eating meat. Try some new vegetarian recipes!',
      icon: '🥗',
      difficulty: ChallengeDifficulty.easy,
      xpReward: 35,
      durationDays: 1,
      category: 'food',
      steps: [
        'Plan your meals for the day (all vegetarian)',
        'Prepare or buy meat-free breakfast',
        'Enjoy a veggie lunch',
        'Finish strong with a plant-based dinner',
      ],
      carbonSavingKg: 4.5,
    ),
    const Challenge(
      id: 'ch_3',
      title: 'No-Screen Evening',
      description: 'Turn off all screens after 8 PM. Read a book, go for a walk, or just relax.',
      icon: '📵',
      difficulty: ChallengeDifficulty.easy,
      xpReward: 25,
      durationDays: 1,
      category: 'digital',
      steps: [
        'Set a reminder for 8 PM',
        'Power down your devices',
        'Do something offline you enjoy',
      ],
      carbonSavingKg: 0.1,
    ),
    const Challenge(
      id: 'ch_4',
      title: 'Cold Wash Week',
      description: 'Wash all your clothes in cold water for a week. Most modern detergents work great at low temps.',
      icon: '🧊',
      difficulty: ChallengeDifficulty.medium,
      xpReward: 60,
      durationDays: 7,
      category: 'energy',
      steps: [
        'Switch washing machine to cold/30°C setting',
        'Do at least 3 loads this week on cold',
        'Notice any difference in cleanliness? (probably not!)',
      ],
      carbonSavingKg: 3.6,
    ),
    const Challenge(
      id: 'ch_5',
      title: 'Public Transport Week',
      description: 'Ditch the car and use public transit for your commute all week.',
      icon: '🚌',
      difficulty: ChallengeDifficulty.medium,
      xpReward: 75,
      durationDays: 7,
      category: 'transport',
      steps: [
        'Plan your routes using public transit apps',
        'Get a weekly pass if available',
        'Take the bus/train for 5 commuting days',
        'Log each trip in the tracker',
      ],
      carbonSavingKg: 12.0,
    ),
    const Challenge(
      id: 'ch_6',
      title: 'Zero Waste Lunch',
      description: 'Bring a zero-waste packed lunch every day for a week. No disposable packaging.',
      icon: '🍱',
      difficulty: ChallengeDifficulty.medium,
      xpReward: 65,
      durationDays: 7,
      category: 'food',
      steps: [
        'Get a reusable lunch container and water bottle',
        'Prep meals at home with minimal packaging',
        'Pack lunch for 5 work/school days',
        'Avoid single-use plastic completely',
      ],
      carbonSavingKg: 2.5,
    ),
    const Challenge(
      id: 'ch_7',
      title: 'Unplug Everything',
      description: 'Unplug all devices and chargers when not in use for 2 weeks. Vampire energy is real!',
      icon: '🔌',
      difficulty: ChallengeDifficulty.medium,
      xpReward: 70,
      durationDays: 14,
      category: 'energy',
      steps: [
        'Identify all devices that stay plugged in',
        'Unplug chargers, TVs, and appliances when not using them',
        'Use power strips for easy on/off switching',
        'Keep this up for 14 days',
      ],
      carbonSavingKg: 5.0,
    ),
    const Challenge(
      id: 'ch_8',
      title: 'Bike to Work Month',
      description: 'Cycle to work or school at least 3 times a week for a full month.',
      icon: '🚴',
      difficulty: ChallengeDifficulty.hard,
      xpReward: 150,
      durationDays: 30,
      category: 'transport',
      steps: [
        'Get your bike in working condition',
        'Plan your cycling route',
        'Cycle at least 3x per week',
        'Track your rides in the app',
        'Complete 12+ cycling commutes this month',
      ],
      carbonSavingKg: 30.0,
    ),
    const Challenge(
      id: 'ch_9',
      title: 'Plant-Based Month',
      description: 'Eat fully plant-based for 30 days. This is the single biggest dietary change you can make for the planet.',
      icon: '🌱',
      difficulty: ChallengeDifficulty.hard,
      xpReward: 200,
      durationDays: 30,
      category: 'food',
      steps: [
        'Research plant-based recipes you actually want to eat',
        'Stock up on essentials (legumes, grains, vegetables, nuts)',
        'Go fully vegan for breakfast the first week',
        'Expand to all meals by week 2',
        'Complete the full 30 days',
      ],
      carbonSavingKg: 60.0,
    ),
    const Challenge(
      id: 'ch_10',
      title: 'Energy Audit',
      description: 'Do a full energy audit of your home. Identify leaks, inefficiencies, and fix at least 3 things.',
      icon: '🔍',
      difficulty: ChallengeDifficulty.hard,
      xpReward: 120,
      durationDays: 14,
      category: 'energy',
      steps: [
        'Check all windows and doors for drafts',
        'Review your energy bill for patterns',
        'Switch to LED bulbs where you havent already',
        'Set your water heater to 60°C max',
        'Fix at least 3 energy inefficiencies',
      ],
      carbonSavingKg: 25.0,
    ),
    const Challenge(
      id: 'ch_11',
      title: 'No-Buy Week',
      description: 'Avoid buying anything non-essential for one week. Appreciate what you already have.',
      icon: '🛑',
      difficulty: ChallengeDifficulty.medium,
      xpReward: 55,
      durationDays: 7,
      category: 'shopping',
      steps: [
        'Define what counts as essential (food, medicine, etc.)',
        'Unsubscribe from marketing emails for the week',
        'Resist impulse purchases',
        'Log any temptations you avoided',
      ],
      carbonSavingKg: 8.0,
    ),
    const Challenge(
      id: 'ch_12',
      title: '5-Minute Shower Challenge',
      description: 'Keep all your showers under 5 minutes for a week. Use a timer!',
      icon: '⏱️',
      difficulty: ChallengeDifficulty.easy,
      xpReward: 40,
      durationDays: 7,
      category: 'energy',
      steps: [
        'Set a 5-minute timer before each shower',
        'Keep showers under 5 minutes for 7 days straight',
        'Track your water savings',
      ],
      carbonSavingKg: 2.8,
    ),
  ];

  void _seedUserChallenges() {
    // give the demo user a couple of in-progress and completed challenges
    _userChallenges.addAll([
      UserChallenge(
        id: const Uuid().v4(),
        userId: 'demo-user-001',
        challengeId: 'ch_1',
        status: ChallengeStatus.completed,
        startedAt: DateTime.now().subtract(const Duration(days: 5)),
        completedAt: DateTime.now().subtract(const Duration(days: 5)),
        progress: 100,
        stepsCompleted: [true, true, true],
      ),
      UserChallenge(
        id: const Uuid().v4(),
        userId: 'demo-user-001',
        challengeId: 'ch_2',
        status: ChallengeStatus.completed,
        startedAt: DateTime.now().subtract(const Duration(days: 3)),
        completedAt: DateTime.now().subtract(const Duration(days: 3)),
        progress: 100,
        stepsCompleted: [true, true, true, true],
      ),
      UserChallenge(
        id: const Uuid().v4(),
        userId: 'demo-user-001',
        challengeId: 'ch_5',
        status: ChallengeStatus.inProgress,
        startedAt: DateTime.now().subtract(const Duration(days: 2)),
        progress: 40,
        stepsCompleted: [true, true, false, false],
      ),
      UserChallenge(
        id: const Uuid().v4(),
        userId: 'demo-user-001',
        challengeId: 'ch_7',
        status: ChallengeStatus.inProgress,
        startedAt: DateTime.now().subtract(const Duration(days: 4)),
        progress: 25,
        stepsCompleted: [true, false, false, false],
      ),
    ]);
  }

  // get all available challenges
  Future<List<Challenge>> getAvailableChallenges() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(availableChallenges);
  }

  // get challenges filtered by category
  Future<List<Challenge>> getChallengesByCategory(String category) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return availableChallenges.where((c) => c.category == category).toList();
  }

  // get user's active and completed challenges
  Future<List<UserChallenge>> getUserChallenges(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _userChallenges.where((uc) => uc.userId == userId).toList();
  }

  // start a new challenge
  Future<UserChallenge> startChallenge(
      String userId, String challengeId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final challenge =
        availableChallenges.firstWhere((c) => c.id == challengeId);

    final userChallenge = UserChallenge(
      id: const Uuid().v4(),
      userId: userId,
      challengeId: challengeId,
      status: ChallengeStatus.inProgress,
      startedAt: DateTime.now(),
      stepsCompleted: List.filled(challenge.steps.length, false),
    );

    _userChallenges.add(userChallenge);
    return userChallenge;
  }

  // toggle a step's completion
  Future<UserChallenge> toggleStep(
      String userChallengeId, int stepIndex) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final idx = _userChallenges.indexWhere((uc) => uc.id == userChallengeId);
    if (idx == -1) throw Exception('Challenge not found');

    final current = _userChallenges[idx];
    final steps = List<bool>.from(current.stepsCompleted);
    steps[stepIndex] = !steps[stepIndex];

    // calculate new progress
    final completedCount = steps.where((s) => s).length;
    final totalSteps = steps.length;
    final progress = ((completedCount / totalSteps) * 100).round();

    // auto-complete if all steps are done
    final isComplete = completedCount == totalSteps;

    final updated = current.copyWith(
      stepsCompleted: steps,
      progress: progress,
      status: isComplete ? ChallengeStatus.completed : ChallengeStatus.inProgress,
      completedAt: isComplete ? DateTime.now() : null,
    );

    _userChallenges[idx] = updated;
    return updated;
  }

  // get count of completed challenges
  Future<int> getCompletedCount(String userId) async {
    return _userChallenges
        .where((uc) => uc.userId == userId && uc.isCompleted)
        .length;
  }
}
