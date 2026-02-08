import 'package:equatable/equatable.dart';

// a single entry in the community leaderboard
// we keep it separate from UserModel because leaderboard only needs a subset
class LeaderboardEntry extends Equatable implements Comparable<LeaderboardEntry> {
  final String userId;
  final String name;
  final String? photoUrl;
  final int totalXp;
  final int level;
  final String levelName;
  final double carbonSaved;
  final int currentStreak;

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    this.photoUrl,
    required this.totalXp,
    required this.level,
    required this.levelName,
    required this.carbonSaved,
    required this.currentStreak,
  });

  // default sorting is by xp descending
  @override
  int compareTo(LeaderboardEntry other) {
    return other.totalXp.compareTo(totalXp);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'photoUrl': photoUrl,
      'totalXp': totalXp,
      'level': level,
      'levelName': levelName,
      'carbonSaved': carbonSaved,
      'currentStreak': currentStreak,
    };
  }

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntry(
      userId: map['userId'] as String,
      name: map['name'] as String,
      photoUrl: map['photoUrl'] as String?,
      totalXp: map['totalXp'] as int,
      level: map['level'] as int,
      levelName: map['levelName'] as String,
      carbonSaved: (map['carbonSaved'] as num).toDouble(),
      currentStreak: map['currentStreak'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [userId, totalXp];
}

// different ways to sort/filter the leaderboard
enum LeaderboardSortBy {
  xp('XP Points'),
  carbonSaved('Carbon Saved'),
  streak('Current Streak'),
  level('Level');

  final String label;
  const LeaderboardSortBy(this.label);
}

enum LeaderboardTimeframe {
  weekly('This Week'),
  monthly('This Month'),
  allTime('All Time');

  final String label;
  const LeaderboardTimeframe(this.label);
}
