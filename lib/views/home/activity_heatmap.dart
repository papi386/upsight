import 'package:flutter/material.dart';
import '../../models/app_stats.dart';

/// GitHub-style contribution heatmap.
/// Renders the last 365 days as a grid of colored squares.
class ActivityHeatmap extends StatelessWidget {
  final AppStats stats;
  const ActivityHeatmap({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Activity',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontFamily: 'RobotoMono',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _HeatmapGrid(activityMap: stats.activityMap),
          ),
          const SizedBox(height: 6),
          const _Legend(),
        ],
      ),
    );
  }
}

class _HeatmapGrid extends StatelessWidget {
  final Map<String, int> activityMap;
  const _HeatmapGrid({super.key, required this.activityMap});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startRaw = today.subtract(const Duration(days: 364));
    final startDay = startRaw.subtract(Duration(days: startRaw.weekday % 7));

    final weeks = <List<DateTime>>[];
    var cursor = startDay;

    while (!cursor.isAfter(today)) {
      final week = <DateTime>[];
      for (int d = 0; d < 7; d++) {
        week.add(cursor);
        cursor = cursor.add(const Duration(days: 1));
      }
      weeks.add(week);
    }

    final monthLabels = <int, String>{};
    for (int w = 0; w < weeks.length; w++) {
      final wed = weeks[w][3];
      final mon = _monthAbbr(wed.month);
      if (w == 0 || _monthAbbr(weeks[w - 1][3].month) != mon) {
        monthLabels[w] = mon;
      }
    }

    const cellSize = 11.0;
    const gap = 2.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          children: [
            const SizedBox(height: 16),
            ...List.generate(7, (i) {
              final labels = ['Su','Mo','Tu','We','Th','Fr','Sa'];
              return SizedBox(
                height: cellSize + gap,
                child: (i % 2 == 1)
                    ? Text(labels[i],
                    style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 9,
                        fontFamily: 'RobotoMono'))
                    : const SizedBox.shrink(),
              );
            }),
          ],
        ),
        const SizedBox(width: 4),

        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(weeks.length, (w) {
            final week = weeks[w];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: 16,
                  child: monthLabels.containsKey(w)
                      ? Text(monthLabels[w]!,
                      style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 9,
                          fontFamily: 'RobotoMono'))
                      : null,
                ),
                ...List.generate(7, (d) {
                  final date = week[d];
                  final key = _dateKey(date);
                  final count = activityMap[key] ?? 0;
                  final isFuture = date.isAfter(today);

                  return Padding(
                    padding: const EdgeInsets.all(gap / 2),
                    child: Tooltip(
                      message: isFuture
                          ? ''
                          : '$count action${count != 1 ? 's' : ''} on ${_formatDate(date)}',
                      child: Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          color: isFuture ? Colors.transparent : _colorForCount(count),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({super.key});

  @override
  Widget build(BuildContext context) {
    final levels = [
      Colors.grey[800]!,
      const Color(0xFF39D353),
      const Color(0xFF26A641),
      const Color(0xFF006D32),
      const Color(0xFF0E4429),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const Text('Less',
            style: TextStyle(color: Colors.grey, fontSize: 10, fontFamily: 'RobotoMono')),
        const SizedBox(width: 4),
        ...levels.map((c) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
          ),
        )),
        const SizedBox(width: 4),
        const Text('More',
            style: TextStyle(color: Colors.grey, fontSize: 10, fontFamily: 'RobotoMono')),
      ],
    );
  }
}

Color _colorForCount(int count) {
  if (count == 0) return Colors.grey[800]!;
  if (count <= 4) return const Color(0xFF39D353);
  if (count <= 9) return const Color(0xFF26A641);
  if (count <= 14) return const Color(0xFF006D32);
  return const Color(0xFF0E4429);
}

String _dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _formatDate(DateTime d) {
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

String _monthAbbr(int m) {
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return months[m - 1];
}