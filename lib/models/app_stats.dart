/// All the numbers the home-screen needs.  Populated by StatsService.
class AppStats {
  /// How many consecutive days the user has logged in (or done anything).
  final int loginStreak;

  /// date-string (yyyy-MM-dd) → number-of-actions that day.
  /// Used to paint the GitHub-style heatmap.
  final Map<String, int> activityMap;

  /// Per-action totals.  Keys match the strings logged via DatabaseService.logAction().
  final Map<String, int> actionCounts;

  const AppStats({
    this.loginStreak = 0,
    this.activityMap = const {},
    this.actionCounts = const {},
  });

  // ─── Convenience getters ────────────────────────────────────────
  int get textExtractions => actionCounts['text_extraction'] ?? 0;
  int get enhancements    => actionCounts['enhancement'] ?? 0;
  int get searches        => actionCounts['visual_search'] ?? 0;
  int get crops           => actionCounts['crop'] ?? 0;
  int get bgRemovals      => actionCounts['background_removal'] ?? 0;
  int get totalActions    => actionCounts.values.fold(0, (a, b) => a + b);
}