import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/leaderboard_entry.dart';
import '../../providers/auth_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../widgets/leaderboard_tile.dart';

// community leaderboard with search, sort options, and top 3 podium
// users can sort by XP, carbon saved, streak, or level

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaderboard = context.watch<LeaderboardProvider>();
    final auth = context.watch<AuthProvider>();
    final entries = leaderboard.entries;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search users...',
                  border: InputBorder.none,
                  fillColor: Colors.transparent,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontSize: 16),
                onChanged: (q) => leaderboard.search(q),
              )
            : const Text('Leaderboard'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  leaderboard.clearSearch();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // sort options
          if (!_showSearch)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: LeaderboardSortBy.values.map((sort) {
                  final isSelected = leaderboard.sortBy == sort;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(sort.label),
                      selected: isSelected,
                      onSelected: (_) => leaderboard.setSortBy(sort),
                      selectedColor: AppTheme.primaryTeal.withOpacity(0.15),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.primaryTeal
                            : AppTheme.textMedium,
                      ),
                      backgroundColor: AppTheme.surfaceCard,
                      side: BorderSide(
                        color: isSelected
                            ? AppTheme.primaryTeal.withOpacity(0.3)
                            : AppTheme.textHint.withOpacity(0.2),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // your rank summary
          if (!leaderboard.isSearching && auth.user != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: AppTheme.radiusMedium,
              ),
              child: Row(
                children: [
                  const Text(
                    'Your Rank',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${leaderboard.currentUserRank}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    ' of ${leaderboard.totalUsers}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 4),

          // top 3 podium (only when not searching and sorted by xp)
          if (!leaderboard.isSearching &&
              entries.length >= 3 &&
              leaderboard.sortBy == LeaderboardSortBy.xp)
            _buildPodium(entries.take(3).toList()),

          // list
          Expanded(
            child: leaderboard.isLoading
                ? const Center(child: CircularProgressIndicator())
                : entries.isEmpty
                    ? Center(
                        child: Text(
                          leaderboard.isSearching
                              ? 'No users found'
                              : 'Loading...',
                          style: const TextStyle(color: AppTheme.textLight),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          // skip top 3 if showing podium
                          final skipPodium = !leaderboard.isSearching &&
                              leaderboard.sortBy == LeaderboardSortBy.xp &&
                              entries.length >= 3;
                          if (skipPodium && index < 3) {
                            return const SizedBox.shrink();
                          }

                          return LeaderboardTile(
                            entry: entries[index],
                            rank: index + 1,
                            isCurrentUser:
                                entries[index].userId == auth.user?.id,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(List<LeaderboardEntry> top3) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          Expanded(child: _buildPodiumEntry(top3[1], 2, 80)),
          const SizedBox(width: 8),
          // 1st place
          Expanded(child: _buildPodiumEntry(top3[0], 1, 100)),
          const SizedBox(width: 8),
          // 3rd place
          Expanded(child: _buildPodiumEntry(top3[2], 3, 65)),
        ],
      ),
    );
  }

  Widget _buildPodiumEntry(LeaderboardEntry entry, int rank, double height) {
    final medals = ['', '🥇', '🥈', '🥉'];
    final colors = [
      Colors.transparent,
      const Color(0xFFFFD700),
      const Color(0xFFC0C0C0),
      const Color(0xFFCD7F32),
    ];

    return Column(
      children: [
        // avatar
        CircleAvatar(
          radius: rank == 1 ? 28 : 22,
          backgroundColor: AppTheme.primaryTeal,
          child: Text(
            entry.name[0].toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: rank == 1 ? 20 : 16,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.name.split(' ').first,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '${entry.totalXp} XP',
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textLight,
          ),
        ),
        const SizedBox(height: 4),
        // podium bar
        Container(
          height: height,
          decoration: BoxDecoration(
            color: colors[rank].withOpacity(0.2),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              medals[rank],
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
      ],
    );
  }
}
