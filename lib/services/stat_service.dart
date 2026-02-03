import '../models/app_stats.dart';
import 'database_service.dart';

class StatsService {
  final DatabaseService _db = DatabaseService();

  Future<AppStats> loadStats(String userId) async {
    final streak     = await _calcStreak(userId);
    final activityMap = await _buildActivityMap(userId);
    final counts     = await _buildActionCounts(userId);

    return AppStats(
      loginStreak:  streak,
      activityMap:  activityMap,
      actionCounts: counts,
    );
  }

  // ─── Streak ─────────────────────────────────────────────────────
  /// Walk backwards from today counting consecutive days with login activity.
  /// Only counts unique login days - multiple logins on the same day = 1 streak.
  /// If you miss a day, the streak resets to 0.
  Future<int> _calcStreak(String userId) async {
    final db = await _db.database;

    // Get all distinct login dates, newest first
    final rows = await db.rawQuery(
      'SELECT DISTINCT date FROM activity_log WHERE userId = ? AND action = ? ORDER BY date DESC',
      [userId, 'login'],
    );

    if (rows.isEmpty) return 0;

    int streak = 0;
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';

    // Start checking from today
    var expectedDate = today;

    for (final row in rows) {
      final loginDateStr = row['date'] as String;
      final loginDate = DateTime.parse(loginDateStr);
      final expectedKey = '${expectedDate.year}-${expectedDate.month.toString().padLeft(2,'0')}-${expectedDate.day.toString().padLeft(2,'0')}';

      // Check if this login is for the expected date
      if (loginDateStr == expectedKey) {
        streak++;
        // Move to the previous day
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else {
        // Gap found - streak is broken
        break;
      }
    }

    return streak;
  }

  // ─── Activity Map (heatmap data) ────────────────────────────────
  /// Returns { "2025-03-15" → 4, ... } for the last 365 days.
  Future<Map<String, int>> _buildActivityMap(String userId) async {
    final db   = await _db.database;
    final year = DateTime.now().subtract(const Duration(days: 365));
    final from = '${year.year}-${year.month.toString().padLeft(2,'0')}-${year.day.toString().padLeft(2,'0')}';

    final rows = await db.rawQuery(
      'SELECT date, COUNT(*) as cnt FROM activity_log '
          'WHERE userId = ? AND date >= ? GROUP BY date',
      [userId, from],
    );

    final map = <String, int>{};
    for (final row in rows) {
      map[row['date'] as String] = row['cnt'] as int;
    }
    return map;
  }

  // ─── Action Counts ──────────────────────────────────────────────
  /// Returns { "enhancement" → 12, "text_extraction" → 5, … }
  Future<Map<String, int>> _buildActionCounts(String userId) async {
    final db = await _db.database;

    final rows = await db.rawQuery(
      'SELECT action, COUNT(*) as cnt FROM activity_log '
          'WHERE userId = ? GROUP BY action',
      [userId],
    );

    final map = <String, int>{};
    for (final row in rows) {
      map[row['action'] as String] = row['cnt'] as int;
    }
    return map;
  }
}