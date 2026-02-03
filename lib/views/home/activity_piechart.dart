import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../models/app_stats.dart';

/// Pie chart showing usage percentage of each action
class ActivityPieChart extends StatelessWidget {
  final AppStats stats;
  const ActivityPieChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Action Usage',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontFamily: 'RobotoMono',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _PieChartWidget(actionCounts: stats.actionCounts),
          const SizedBox(height: 20),
          _Legend(actionCounts: stats.actionCounts),
        ],
      ),
    );
  }
}

class _PieChartWidget extends StatelessWidget {
  final Map<String, int> actionCounts;
  const _PieChartWidget({required this.actionCounts});

  @override
  Widget build(BuildContext context) {
    // Filter out login actions and calculate total
    final filteredCounts = Map<String, int>.from(actionCounts)..remove('login');
    final total = filteredCounts.values.fold(0, (sum, count) => sum + count);

    if (total == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Text(
            'No actions yet',
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
      );
    }

    return Center(
      child: SizedBox(
        width: 200,
        height: 200,
        child: CustomPaint(
          painter: _PieChartPainter(
            actionCounts: filteredCounts,
            total: total,
          ),
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final Map<String, int> actionCounts;
  final int total;

  _PieChartPainter({required this.actionCounts, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    double startAngle = -math.pi / 2; // Start from top

    actionCounts.forEach((action, count) {
      final sweepAngle = (count / total) * 2 * math.pi;
      final paint = Paint()
        ..color = _getColorForAction(action)
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // Draw border between slices
      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      startAngle += sweepAngle;
    });

    // Draw center circle for donut effect
    final centerPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.5, centerPaint);

    // Draw total count in center
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$total\nActions',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Legend extends StatelessWidget {
  final Map<String, int> actionCounts;
  const _Legend({required this.actionCounts});

  @override
  Widget build(BuildContext context) {
    // Filter out login
    final filteredCounts = Map<String, int>.from(actionCounts)..remove('login');
    final total = filteredCounts.values.fold(0, (sum, count) => sum + count);

    if (total == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Colors.white24, height: 32),
        const Text(
          'Legend',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontFamily: 'RobotoMono',
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...filteredCounts.entries.map((entry) {
          final percentage = ((entry.value / total) * 100).toStringAsFixed(1);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _getColorForAction(entry.key),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getActionLabel(entry.key),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontFamily: 'RobotoMono',
                    ),
                  ),
                ),
                Text(
                  '${entry.value} ($percentage%)',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontFamily: 'RobotoMono',
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}

Color _getColorForAction(String action) {
  switch (action) {
    case 'text_extraction':
      return const Color(0xFF00D9FF); // Cyan
    case 'enhancement':
      return const Color(0xFFFF6B9D); // Pink
    case 'visual_search':
      return const Color(0xFF9D4EDD); // Purple
    case 'crop':
      return const Color(0xFFFFA500); // Orange
    case 'background_removal':
      return const Color(0xFF39D353); // Green
    default:
      return Colors.grey;
  }
}

String _getActionLabel(String action) {
  switch (action) {
    case 'text_extraction':
      return 'Text Extraction';
    case 'enhancement':
      return 'Enhancement';
    case 'visual_search':
      return 'Visual Search';
    case 'crop':
      return 'Crop';
    case 'background_removal':
      return 'Background Removal';
    default:
      return action;
  }
}