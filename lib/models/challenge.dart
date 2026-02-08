import 'package:equatable/equatable.dart';

enum ChallengeDifficulty { easy, medium, hard }

enum ChallengeStatus { locked, available, inProgress, completed }

// challenge model - these are the eco challenges users can take on
// some are daily, some weekly, and a few are one-time achievements
class Challenge extends Equatable {
  final String id;
  final String title;
  final String description;
  final String icon;
  final ChallengeDifficulty difficulty;
  final int xpReward;
  final int durationDays; // how many days to complete it
  final String category; // transport, food, energy, lifestyle
  final List<String> steps; // sub-tasks or tips for completing
  final double carbonSavingKg; // estimated CO2 saved by completing

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.difficulty,
    required this.xpReward,
    required this.durationDays,
    required this.category,
    this.steps = const [],
    this.carbonSavingKg = 0,
  });

  // difficulty color label for UI
  String get difficultyLabel {
    switch (difficulty) {
      case ChallengeDifficulty.easy:
        return 'Easy';
      case ChallengeDifficulty.medium:
        return 'Medium';
      case ChallengeDifficulty.hard:
        return 'Hard';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'difficulty': difficulty.name,
      'xpReward': xpReward,
      'durationDays': durationDays,
      'category': category,
      'steps': steps,
      'carbonSavingKg': carbonSavingKg,
    };
  }

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      icon: map['icon'] as String,
      difficulty: ChallengeDifficulty.values
          .firstWhere((d) => d.name == map['difficulty']),
      xpReward: map['xpReward'] as int,
      durationDays: map['durationDays'] as int,
      category: map['category'] as String,
      steps: List<String>.from(map['steps'] ?? []),
      carbonSavingKg: (map['carbonSavingKg'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, title, difficulty];
}

// tracks a user's progress on a specific challenge
class UserChallenge extends Equatable {
  final String id;
  final String userId;
  final String challengeId;
  final ChallengeStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int progress; // 0-100 percentage
  final List<bool> stepsCompleted;

  const UserChallenge({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.status,
    required this.startedAt,
    this.completedAt,
    this.progress = 0,
    this.stepsCompleted = const [],
  });

  bool get isCompleted => status == ChallengeStatus.completed;

  UserChallenge copyWith({
    ChallengeStatus? status,
    DateTime? completedAt,
    int? progress,
    List<bool>? stepsCompleted,
  }) {
    return UserChallenge(
      id: id,
      userId: userId,
      challengeId: challengeId,
      status: status ?? this.status,
      startedAt: startedAt,
      completedAt: completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
      stepsCompleted: stepsCompleted ?? this.stepsCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'challengeId': challengeId,
      'status': status.name,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'progress': progress,
      'stepsCompleted': stepsCompleted,
    };
  }

  factory UserChallenge.fromMap(Map<String, dynamic> map) {
    return UserChallenge(
      id: map['id'] as String,
      userId: map['userId'] as String,
      challengeId: map['challengeId'] as String,
      status: ChallengeStatus.values
          .firstWhere((s) => s.name == map['status']),
      startedAt: DateTime.parse(map['startedAt'] as String),
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      progress: map['progress'] as int? ?? 0,
      stepsCompleted: List<bool>.from(map['stepsCompleted'] ?? []),
    );
  }

  @override
  List<Object?> get props => [id, userId, challengeId, status];
}
