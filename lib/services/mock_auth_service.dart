import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

// mock auth service for development and demo purposes
// stores users in memory so everything resets on restart
// but the flow is realistic enough for testing and demos

class MockAuthService implements AuthService {
  // in-memory user store - simulates a database
  final Map<String, _MockUserRecord> _users = {};
  UserModel? _currentUser;

  // broadcast stream so multiple listeners can subscribe
  final _authController = StreamController<UserModel?>.broadcast();

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Stream<UserModel?> get authStateChanges => _authController.stream;

  // add a seed user so there's always someone to log in as
  MockAuthService() {
    _seedDemoUser();
  }

  void _seedDemoUser() {
    const demoId = 'demo-user-001';
    _users['demo@ecotrack.com'] = _MockUserRecord(
      email: 'demo@ecotrack.com',
      password: 'Demo1234',
      user: UserModel(
        id: demoId,
        name: 'Demo User',
        email: 'demo@ecotrack.com',
        totalXp: 750,
        currentStreak: 5,
        longestStreak: 12,
        joinedAt: DateTime.now().subtract(const Duration(days: 30)),
        lastActiveAt: DateTime.now(),
        totalCarbonSaved: 142.5,
        activitiesLogged: 47,
        challengesCompleted: 6,
        earnedBadgeIds: ['streak_3', 'streak_7', 'activities_10', 'challenges_1'],
      ),
    );
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    // simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final record = _users[email.toLowerCase().trim()];
    if (record == null) {
      throw AuthException('No account found with that email');
    }
    if (record.password != password) {
      throw AuthException('Incorrect password');
    }

    _currentUser = record.user.copyWith(lastActiveAt: DateTime.now());
    _authController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    final normalizedEmail = email.toLowerCase().trim();
    if (_users.containsKey(normalizedEmail)) {
      throw AuthException('An account with this email already exists');
    }

    final newUser = UserModel.newUser(
      id: const Uuid().v4(),
      name: name.trim(),
      email: normalizedEmail,
    );

    _users[normalizedEmail] = _MockUserRecord(
      email: normalizedEmail,
      password: password,
      user: newUser,
    );

    _currentUser = newUser;
    _authController.add(_currentUser);
    return newUser;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    _authController.add(null);
  }

  @override
  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final normalizedEmail = email.toLowerCase().trim();
    if (!_users.containsKey(normalizedEmail)) {
      throw AuthException('No account found with that email');
    }
    // in mock mode we just pretend to send the email
  }

  @override
  Future<void> updateProfile({String? name, String? photoUrl}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (_currentUser == null) throw AuthException('Not signed in');

    _currentUser = _currentUser!.copyWith(
      name: name,
      photoUrl: photoUrl,
    );

    // update the stored record too
    final record = _users[_currentUser!.email];
    if (record != null) {
      _users[_currentUser!.email] = _MockUserRecord(
        email: record.email,
        password: record.password,
        user: _currentUser!,
      );
    }

    _authController.add(_currentUser);
  }

  // helper to update user stats from other services
  void updateUserStats(UserModel updatedUser) {
    _currentUser = updatedUser;
    final record = _users[_currentUser!.email];
    if (record != null) {
      _users[_currentUser!.email] = _MockUserRecord(
        email: record.email,
        password: record.password,
        user: updatedUser,
      );
    }
    _authController.add(_currentUser);
  }

  void dispose() {
    _authController.close();
  }
}

// simple record to pair a password with a user
class _MockUserRecord {
  final String email;
  final String password;
  final UserModel user;

  _MockUserRecord({
    required this.email,
    required this.password,
    required this.user,
  });
}

// custom exception type so the UI can show friendly messages
class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
