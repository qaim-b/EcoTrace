import '../models/leaderboard_entry.dart';
import '../utils/helpers.dart';

// mock leaderboard service
// generates fake community data to make the app feel alive

class LeaderboardService {
  // cached entries so we dont regenerate every time
  List<LeaderboardEntry>? _cachedEntries;

  // generates a realistic set of leaderboard entries
  // these are fake users but the data distributions are semi-realistic
  List<LeaderboardEntry> _generateEntries() {
    if (_cachedEntries != null) return _cachedEntries!;

    // sample names to make it look like a real community
    final names = [
      'Alex Chen', 'Priya Sharma', 'Marcus Johnson', 'Sofia Rodriguez',
      'Yuki Tanaka', 'Emma Wilson', 'Omar Hassan', 'Lily Zhang',
      'Noah Kim', 'Ava Thompson', 'Lucas Patel', 'Mia Anderson',
      'Ethan Brown', 'Isabella Garcia', 'Liam Davis', 'Chloe Martinez',
      'Kai Watanabe', 'Zara Ali', 'Felix Mueller', 'Amara Okafor',
      'Rio Nakamura', 'Sarah Park', 'James Lee', 'Nina Volkov',
      'Oscar Lindqvist', 'Elena Costa', 'Aiden Murphy', 'Hannah Schmidt',
      'Ravi Gupta', 'Maya Collins',
    ];

    final entries = <LeaderboardEntry>[];

    for (int i = 0; i < names.length; i++) {
      // generate xp with a rough exponential distribution
      // top few users have high xp, most are mid-range
      final xp = _generateXp(i, names.length);
      final level = Helpers.calculateLevel(xp);
      final levelName = Helpers.levelName(xp);

      entries.add(LeaderboardEntry(
        userId: 'user-$i',
        name: names[i],
        totalXp: xp,
        level: level,
        levelName: levelName,
        carbonSaved: xp * 0.18 + (i % 5) * 15.0, // loosely tied to xp
        currentStreak: _generateStreak(i),
      ));
    }

    // sort by xp descending (using our merge sort from helpers)
    _cachedEntries = Helpers.mergeSort<LeaderboardEntry>(
      entries,
      (a, b) => b.totalXp.compareTo(a.totalXp),
    );

    return _cachedEntries!;
  }

  // xp distribution - roughly exponential decay
  // top users worked hard, most people are casual
  int _generateXp(int index, int total) {
    // pseudo-random but deterministic based on index
    final base = ((total - index) / total * 4000).round();
    final variance = (index * 137) % 500; // cheap hash-like variance
    return base + variance;
  }

  int _generateStreak(int index) {
    // most people have small streaks, a few have large ones
    final streaks = [0, 1, 2, 3, 5, 7, 1, 0, 14, 3, 2, 1, 21, 0, 5, 8,
                     0, 1, 45, 2, 3, 0, 7, 1, 0, 12, 3, 0, 2, 30];
    return streaks[index % streaks.length];
  }

  Future<List<LeaderboardEntry>> getLeaderboard({
    LeaderboardSortBy sortBy = LeaderboardSortBy.xp,
    LeaderboardTimeframe timeframe = LeaderboardTimeframe.allTime,
    int limit = 20,
    int offset = 0,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    var entries = List<LeaderboardEntry>.from(_generateEntries());

    // sort based on selected criteria
    switch (sortBy) {
      case LeaderboardSortBy.xp:
        entries.sort((a, b) => b.totalXp.compareTo(a.totalXp));
        break;
      case LeaderboardSortBy.carbonSaved:
        entries.sort((a, b) => b.carbonSaved.compareTo(a.carbonSaved));
        break;
      case LeaderboardSortBy.streak:
        entries.sort((a, b) => b.currentStreak.compareTo(a.currentStreak));
        break;
      case LeaderboardSortBy.level:
        entries.sort((a, b) => b.level.compareTo(a.level));
        break;
    }

    // pagination
    final start = offset.clamp(0, entries.length);
    final end = (offset + limit).clamp(0, entries.length);
    return entries.sublist(start, end);
  }

  // search users by name - case insensitive substring match
  Future<List<LeaderboardEntry>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (query.trim().isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    return _generateEntries()
        .where((e) => e.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  // find a specific user's rank
  Future<int> getUserRank(String userId) async {
    final entries = _generateEntries();
    final index = entries.indexWhere((e) => e.userId == userId);
    return index >= 0 ? index + 1 : entries.length;
  }

  // get total number of users
  Future<int> getTotalUsers() async {
    return _generateEntries().length;
  }
}
