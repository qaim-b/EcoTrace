import 'package:flutter/material.dart';
import '../models/challenge.dart';
import '../services/challenge_service.dart';
import '../utils/constants.dart';

// manages eco challenges state
// tracks available challenges, user progress, and completions

class ChallengeProvider extends ChangeNotifier {
  final ChallengeService _service;

  List<Challenge> _availableChallenges = [];
  List<UserChallenge> _userChallenges = [];
  bool _isLoading = false;
  String? _error;

  // filter state
  String _selectedCategory = 'all';
  ChallengeDifficulty? _selectedDifficulty;

  ChallengeProvider({ChallengeService? service})
      : _service = service ?? ChallengeService();

  // getters
  List<Challenge> get availableChallenges => _availableChallenges;
  List<UserChallenge> get userChallenges => _userChallenges;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  ChallengeDifficulty? get selectedDifficulty => _selectedDifficulty;

  // filtered challenges based on current filter settings
  List<Challenge> get filteredChallenges {
    var filtered = List<Challenge>.from(_availableChallenges);

    if (_selectedCategory != 'all') {
      filtered = filtered.where((c) => c.category == _selectedCategory).toList();
    }
    if (_selectedDifficulty != null) {
      filtered = filtered.where((c) => c.difficulty == _selectedDifficulty).toList();
    }

    return filtered;
  }

  // challenges the user is currently working on
  List<UserChallenge> get activeChallenges =>
      _userChallenges.where((uc) => uc.status == ChallengeStatus.inProgress).toList();

  // completed ones
  List<UserChallenge> get completedChallenges =>
      _userChallenges.where((uc) => uc.isCompleted).toList();

  // look up the challenge details for a user challenge
  Challenge? getChallengeDetails(String challengeId) {
    try {
      return _availableChallenges.firstWhere((c) => c.id == challengeId);
    } catch (_) {
      return null;
    }
  }

  // check if user already started/completed a challenge
  ChallengeStatus getStatusForChallenge(String challengeId) {
    try {
      final uc = _userChallenges.firstWhere((uc) => uc.challengeId == challengeId);
      return uc.status;
    } catch (_) {
      return ChallengeStatus.available;
    }
  }

  Future<void> loadData(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _availableChallenges = await _service.getAvailableChallenges();
      _userChallenges = await _service.getUserChallenges(userId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load challenges';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<int> startChallenge(String userId, String challengeId) async {
    try {
      final uc = await _service.startChallenge(userId, challengeId);
      _userChallenges.add(uc);
      notifyListeners();
      return 0; // no xp for starting, only completing
    } catch (e) {
      _error = 'Failed to start challenge';
      notifyListeners();
      return 0;
    }
  }

  // toggle a step and check if the whole challenge got completed
  // returns xp earned (>0 if challenge was completed)
  Future<int> toggleStep(String userChallengeId, int stepIndex) async {
    try {
      final updated = await _service.toggleStep(userChallengeId, stepIndex);

      // replace in the list
      final idx = _userChallenges.indexWhere((uc) => uc.id == userChallengeId);
      if (idx >= 0) {
        _userChallenges[idx] = updated;
      }

      notifyListeners();

      // if just completed, return the xp reward
      if (updated.isCompleted) {
        final challenge = getChallengeDetails(updated.challengeId);
        return challenge?.xpReward ?? AppConstants.xpCompleteChallenge;
      }

      return 0;
    } catch (e) {
      _error = 'Failed to update step';
      notifyListeners();
      return 0;
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setDifficulty(ChallengeDifficulty? difficulty) {
    _selectedDifficulty = difficulty;
    notifyListeners();
  }
}
