import 'package:flutter/material.dart' hide Badge;
import '../models/user_model.dart';
import '../models/badge.dart';
import '../services/auth_service.dart';
import '../services/mock_auth_service.dart';
import '../utils/helpers.dart';

// manages auth state and user data across the app
// all screens listen to this for user info and login state

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? MockAuthService() {
    // listen for auth state changes
    _authService.authStateChanges.listen((user) {
      _user = user;
      _status =
          user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
      notifyListeners();
    });
  }

  // getters
  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  // computed user stats
  int get userLevel => _user != null ? Helpers.calculateLevel(_user!.totalXp) : 1;
  String get userLevelName => _user != null ? Helpers.levelName(_user!.totalXp) : 'Seedling';
  double get levelProgress => _user != null ? Helpers.levelProgress(_user!.totalXp) : 0;
  int get xpToNext => _user != null ? Helpers.xpToNextLevel(_user!.totalXp) : 100;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.signIn(email: email, password: password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile({String? name, String? photoUrl}) async {
    try {
      await _authService.updateProfile(name: name, photoUrl: photoUrl);
      // the auth state change listener will update _user
    } catch (e) {
      _errorMessage = 'Failed to update profile';
      notifyListeners();
    }
  }

  // called by other providers when xp or stats change
  void addXp(int amount) {
    if (_user == null) return;
    _user = _user!.copyWith(totalXp: _user!.totalXp + amount);
    _syncUser();
    notifyListeners();
  }

  void incrementStreak() {
    if (_user == null) return;
    final newStreak = _user!.currentStreak + 1;
    _user = _user!.copyWith(
      currentStreak: newStreak,
      longestStreak: newStreak > _user!.longestStreak ? newStreak : _user!.longestStreak,
    );
    _syncUser();
    notifyListeners();
  }

  void incrementActivities() {
    if (_user == null) return;
    _user = _user!.copyWith(
      activitiesLogged: _user!.activitiesLogged + 1,
    );
    _syncUser();
    notifyListeners();
  }

  void incrementChallenges() {
    if (_user == null) return;
    _user = _user!.copyWith(
      challengesCompleted: _user!.challengesCompleted + 1,
    );
    _syncUser();
    notifyListeners();
  }

  void addCarbonSaved(double amount) {
    if (_user == null) return;
    _user = _user!.copyWith(
      totalCarbonSaved: _user!.totalCarbonSaved + amount,
    );
    _syncUser();
    notifyListeners();
  }

  // check for any new badges the user has earned
  List<Badge> checkForNewBadges() {
    if (_user == null) return [];

    final newBadges = BadgeRepository.checkNewBadges(
      currentBadgeIds: _user!.earnedBadgeIds,
      streak: _user!.currentStreak,
      activitiesLogged: _user!.activitiesLogged,
      challengesCompleted: _user!.challengesCompleted,
      carbonSaved: _user!.totalCarbonSaved,
      level: userLevel,
    );

    if (newBadges.isNotEmpty) {
      _user = _user!.copyWith(
        earnedBadgeIds: [
          ..._user!.earnedBadgeIds,
          ...newBadges.map((b) => b.id),
        ],
      );
      _syncUser();
      notifyListeners();
    }

    return newBadges;
  }

  // sync the updated user back to the service
  void _syncUser() {
    if (_user != null && _authService is MockAuthService) {
      (_authService as MockAuthService).updateUserStats(_user!);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
