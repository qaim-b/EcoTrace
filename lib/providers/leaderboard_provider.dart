import 'package:flutter/material.dart';
import '../models/leaderboard_entry.dart';
import '../services/leaderboard_service.dart';

// state management for the community leaderboard
// handles sorting, filtering, search, and pagination

class LeaderboardProvider extends ChangeNotifier {
  final LeaderboardService _service;

  List<LeaderboardEntry> _entries = [];
  List<LeaderboardEntry> _searchResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;
  String _searchQuery = '';

  LeaderboardSortBy _sortBy = LeaderboardSortBy.xp;
  LeaderboardTimeframe _timeframe = LeaderboardTimeframe.allTime;
  int _currentUserRank = 0;
  int _totalUsers = 0;

  LeaderboardProvider({LeaderboardService? service})
      : _service = service ?? LeaderboardService();

  // getters
  List<LeaderboardEntry> get entries => _isSearching ? _searchResults : _entries;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  LeaderboardSortBy get sortBy => _sortBy;
  LeaderboardTimeframe get timeframe => _timeframe;
  int get currentUserRank => _currentUserRank;
  int get totalUsers => _totalUsers;

  Future<void> loadLeaderboard() async {
    _isLoading = true;
    notifyListeners();

    try {
      _entries = await _service.getLeaderboard(
        sortBy: _sortBy,
        timeframe: _timeframe,
      );
      _totalUsers = await _service.getTotalUsers();
      _error = null;
    } catch (e) {
      _error = 'Failed to load leaderboard';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserRank(String userId) async {
    _currentUserRank = await _service.getUserRank(userId);
    notifyListeners();
  }

  void setSortBy(LeaderboardSortBy sort) {
    if (_sortBy == sort) return;
    _sortBy = sort;
    loadLeaderboard();
  }

  void setTimeframe(LeaderboardTimeframe tf) {
    if (_timeframe == tf) return;
    _timeframe = tf;
    loadLeaderboard();
  }

  Future<void> search(String query) async {
    _searchQuery = query;

    if (query.trim().isEmpty) {
      _isSearching = false;
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _service.searchUsers(query);
    } catch (e) {
      _searchResults = [];
    }

    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _isSearching = false;
    _searchResults = [];
    notifyListeners();
  }
}
