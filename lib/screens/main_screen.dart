import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/activity_provider.dart';
import '../providers/challenge_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../providers/step_provider.dart';
import 'home/home_screen.dart';
import 'tracker/tracker_screen.dart';
import 'steps/steps_screen.dart';
import 'challenges/challenges_screen.dart';
import 'leaderboard/leaderboard_screen.dart';
import 'home/impact_screen.dart';
import 'profile/profile_screen.dart';

// the main shell screen with bottom navigation
// loads all user data when it first mounts, then lets users switch between tabs
// using IndexedStack to preserve state when switching tabs

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _dataLoaded = false;

  // all the main app screens
  // bottom nav has 5 items, but we have more screens accessible via tabs/nav
  final _screens = const [
    HomeScreen(),
    TrackerScreen(),
    StepsScreen(),
    ChallengesScreen(),
    LeaderboardScreen(),
    ProfileScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_dataLoaded) {
      _loadAllData();
      _dataLoaded = true;
    }
  }

  Future<void> _loadAllData() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final activityProvider = context.read<ActivityProvider>();
    final challengeProvider = context.read<ChallengeProvider>();
    final leaderboardProvider = context.read<LeaderboardProvider>();
    final stepProvider = context.read<StepProvider>();

    // kick off all data loads in parallel
    await Future.wait([
      activityProvider.loadUserData(user.id),
      challengeProvider.loadData(user.id),
      leaderboardProvider.loadLeaderboard(),
      stepProvider.loadData(),
    ]);

    leaderboardProvider.loadUserRank(user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: 'Track',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_walk_outlined),
              activeIcon: Icon(Icons.directions_walk),
              label: 'Steps',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events_outlined),
              activeIcon: Icon(Icons.emoji_events),
              label: 'Challenges',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.leaderboard_outlined),
              activeIcon: Icon(Icons.leaderboard),
              label: 'Board',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outlined),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
