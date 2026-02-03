import 'package:flutter/material.dart';
import '../../models/app_stats.dart';

/// 2-column grid of stat cards shown below the heatmap.
class ActionStatsGrid extends StatelessWidget {
  final AppStats stats;
  const ActionStatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem('Text Extraction', stats.textExtractions, Icons.text_snippet, Colors.cyanAccent),
      _StatItem('Enhancement',     stats.enhancements,    Icons.auto_fix_high, Colors.orangeAccent),
      _StatItem('Visual Search',   stats.searches,        Icons.travel_explore, Colors.greenAccent),
      _StatItem('Crops',           stats.crops,           Icons.crop,           Colors.purpleAccent),
      _StatItem('BG Removal',      stats.bgRemovals,      Icons.hide_image,     Colors.pinkAccent),
      _StatItem('Total Actions',   stats.totalActions,    Icons.bar_chart,      Colors.white70),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => _StatCard(item: items[i]),
      ),
    );
  }
}

class _StatItem {
  final String  label;
  final int     count;
  final IconData icon;
  final Color   color;
  const _StatItem(this.label, this.count, this.icon, this.color);
}

class _StatCard extends StatelessWidget {
  final _StatItem item;
  const _StatCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // icon row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
              ),
              // count
              Text(
                '${item.count}',
                style: TextStyle(
                  color: item.color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'RobotoMono',
                ),
              ),
            ],
          ),
          // label
          Text(
            item.label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontFamily: 'RobotoMono',
            ),
          ),
        ],
      ),
    );
  }
}