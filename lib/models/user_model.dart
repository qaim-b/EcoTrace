import 'package:equatable/equatable.dart';

// represents a user in the app
// extends Equatable so we can compare user objects easily in tests and providers

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final DateTime joinedAt;
  final DateTime? lastActiveAt;
  final double totalCarbonSaved; // kg CO2 saved vs avg
  final int activitiesLogged;
  final int challengesCompleted;
  final List<String> earnedBadgeIds;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.totalXp = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    required this.joinedAt,
    this.lastActiveAt,
    this.totalCarbonSaved = 0,
    this.activitiesLogged = 0,
    this.challengesCompleted = 0,
    this.earnedBadgeIds = const [],
  });

  // convenience method to create a new user on signup
  factory UserModel.newUser({
    required String id,
    required String name,
    required String email,
  }) {
    return UserModel(
      id: id,
      name: name,
      email: email,
      joinedAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );
  }

  // copyWith for immutable updates - used heavily with Provider
  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    int? totalXp,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActiveAt,
    double? totalCarbonSaved,
    int? activitiesLogged,
    int? challengesCompleted,
    List<String>? earnedBadgeIds,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      totalXp: totalXp ?? this.totalXp,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      joinedAt: joinedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      totalCarbonSaved: totalCarbonSaved ?? this.totalCarbonSaved,
      activitiesLogged: activitiesLogged ?? this.activitiesLogged,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
      earnedBadgeIds: earnedBadgeIds ?? this.earnedBadgeIds,
    );
  }

  // serialization for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'totalXp': totalXp,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'joinedAt': joinedAt.toIso8601String(),
      'lastActiveAt': lastActiveAt?.toIso8601String(),
      'totalCarbonSaved': totalCarbonSaved,
      'activitiesLogged': activitiesLogged,
      'challengesCompleted': challengesCompleted,
      'earnedBadgeIds': earnedBadgeIds,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      photoUrl: map['photoUrl'] as String?,
      totalXp: map['totalXp'] as int? ?? 0,
      currentStreak: map['currentStreak'] as int? ?? 0,
      longestStreak: map['longestStreak'] as int? ?? 0,
      joinedAt: DateTime.parse(map['joinedAt'] as String),
      lastActiveAt: map['lastActiveAt'] != null
          ? DateTime.parse(map['lastActiveAt'] as String)
          : null,
      totalCarbonSaved: (map['totalCarbonSaved'] as num?)?.toDouble() ?? 0,
      activitiesLogged: map['activitiesLogged'] as int? ?? 0,
      challengesCompleted: map['challengesCompleted'] as int? ?? 0,
      earnedBadgeIds: List<String>.from(map['earnedBadgeIds'] ?? []),
    );
  }

  @override
  List<Object?> get props => [id, name, email, totalXp, currentStreak];
}
