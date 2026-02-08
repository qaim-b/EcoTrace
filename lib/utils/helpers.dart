import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

// utility functions used across the app
// mostly formatting and calculation helpers

class Helpers {
  Helpers._();

  // figures out what level the user is at based on their total xp
  // walks through the thresholds map to find the highest level they qualify for
  static int calculateLevel(int totalXp) {
    int level = 1;
    for (final entry in AppConstants.levelThresholds.entries) {
      if (totalXp >= entry.value) {
        level = entry.key;
      } else {
        break;
      }
    }
    return level;
  }

  // how much xp until the next level
  static int xpToNextLevel(int totalXp) {
    final currentLevel = calculateLevel(totalXp);
    if (currentLevel >= 10) return 0; // maxed out
    final nextThreshold = AppConstants.levelThresholds[currentLevel + 1] ?? 0;
    return nextThreshold - totalXp;
  }

  // progress percentage toward the next level (0.0 to 1.0)
  static double levelProgress(int totalXp) {
    final currentLevel = calculateLevel(totalXp);
    if (currentLevel >= 10) return 1.0;

    final currentThreshold = AppConstants.levelThresholds[currentLevel] ?? 0;
    final nextThreshold = AppConstants.levelThresholds[currentLevel + 1] ?? 1;
    final range = nextThreshold - currentThreshold;
    if (range <= 0) return 1.0;

    return (totalXp - currentThreshold) / range;
  }

  // get the nature-themed level name
  static String levelName(int totalXp) {
    final level = calculateLevel(totalXp);
    return AppConstants.levelNames[level] ?? 'Seedling';
  }

  // format carbon values nicely
  // shows "2.3 kg" for small values, "1.2 tonnes" for large ones
  static String formatCarbon(double kgCO2) {
    if (kgCO2 >= 1000) {
      return '${(kgCO2 / 1000).toStringAsFixed(1)} tonnes';
    }
    if (kgCO2 >= 100) {
      return '${kgCO2.toStringAsFixed(0)} kg';
    }
    return '${kgCO2.toStringAsFixed(1)} kg';
  }

  // turn a carbon amount into something people can actually picture
  static String carbonEquivalent(double kgCO2) {
    if (kgCO2 < 1) {
      return 'a short phone charge';
    } else if (kgCO2 < 5) {
      final km = (kgCO2 / 0.21).round();
      return 'driving $km km';
    } else if (kgCO2 < 20) {
      final trees = (kgCO2 / 21.77 * 365).round(); // trees absorb ~21.77 kg/year
      return '$trees tree-days of absorption';
    } else {
      final flights = (kgCO2 / 255).toStringAsFixed(1); // ~255kg for short flight
      return '$flights short flights';
    }
  }

  // date formatting shortcuts
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String formatDateShort(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return DateFormat('EEEE').format(date);
    return DateFormat('MMM d').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  // check if two dates are the same calendar day
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  // show a snackbar with consistent styling
  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // binary search to find where a score ranks in a sorted list
  // returns the 1-based rank position
  // the leaderboard scores come in descending order
  static int findRank(List<int> sortedScoresDesc, int targetScore) {
    int low = 0;
    int high = sortedScoresDesc.length;

    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (sortedScoresDesc[mid] > targetScore) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low + 1; // 1-based ranking
  }

  // group a list of items by a key (used for grouping activities by date, etc.)
  // basically a manual groupBy since we want control over the ordering
  static Map<K, List<V>> groupBy<K, V>(List<V> items, K Function(V) keyFn) {
    final Map<K, List<V>> grouped = {};
    for (final item in items) {
      final key = keyFn(item);
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(item);
    }
    return grouped;
  }

  // merge sort for leaderboard - stable sort matters here
  // so users with the same score keep their original order
  static List<T> mergeSort<T>(List<T> list, int Function(T, T) compare) {
    if (list.length <= 1) return list;

    final mid = list.length ~/ 2;
    final left = mergeSort(list.sublist(0, mid), compare);
    final right = mergeSort(list.sublist(mid), compare);

    return _merge(left, right, compare);
  }

  static List<T> _merge<T>(
      List<T> left, List<T> right, int Function(T, T) compare) {
    final result = <T>[];
    int i = 0, j = 0;

    while (i < left.length && j < right.length) {
      if (compare(left[i], right[j]) <= 0) {
        result.add(left[i++]);
      } else {
        result.add(right[j++]);
      }
    }
    result.addAll(left.sublist(i));
    result.addAll(right.sublist(j));
    return result;
  }
}
