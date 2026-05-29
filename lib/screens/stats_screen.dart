import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/emotion_type.dart';
import '../models/emotion_entry.dart';
import '../providers/emotion_provider.dart';
import '../utils/theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('统计'),
      ),
      child: SafeArea(
        child: Consumer<EmotionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CupertinoActivityIndicator());
          }

          final entries = provider.entries;
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.chart_bar, size: 52, color: AppTheme.textSecondary.withAlpha(100)),
                  const SizedBox(height: 12),
                  const Text('暂无数据', style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
                  const SizedBox(height: 4),
                  const Text('记录更多心情后可查看统计', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          final weekEntries = _getThisWeek(entries);
          final weekStats = provider.getEmotionStats(weekEntries);
          final totalEntries = entries.length;
          final streak = _calculateStreak(entries);

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _buildSummaryCards(totalEntries, streak),
              _buildPieChart(weekStats),
              _buildWeeklyTrend(entries),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
      ),
    );
  }

  List<EmotionEntry> _getThisWeek(List<EmotionEntry> entries) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    return entries.where((e) => e.createdAt.isAfter(start)).toList();
  }

  int _calculateStreak(List<EmotionEntry> entries) {
    if (entries.isEmpty) return 0;
    final days = <String>{};
    for (final e in entries) {
      days.add(DateFormat('yyyy-MM-dd').format(e.createdAt));
    }

    var streak = 0;
    var d = DateTime.now();
    while (true) {
      final key = DateFormat('yyyy-MM-dd').format(d);
      if (days.contains(key)) {
        streak++;
        d = d.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Widget _buildSummaryCards(int total, int streak) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _summaryCard('总记录', '$total 条', CupertinoIcons.doc_text)),
          const SizedBox(width: 12),
          Expanded(child: _summaryCard('连续天数', '$streak 天', CupertinoIcons.flame)),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildPieChart(Map<EmotionType, int> stats) {
    if (stats.isEmpty) return const SizedBox.shrink();

    final total = stats.values.fold<int>(0, (a, b) => a + b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '本周情绪分布',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      sections: stats.entries.map((e) {
                        final color = AppTheme.emotionColor(e.key);
                        final pct = (e.value / total * 100).toStringAsFixed(0);
                        return PieChartSectionData(
                          color: color,
                          value: e.value.toDouble(),
                          title: '$pct%',
                          radius: 55,
                          titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF)),
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: stats.entries.map((e) {
                      final color = AppTheme.emotionColor(e.key);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(e.key.label, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTrend(List<EmotionEntry> entries) {
    final now = DateTime.now();
    final keys = <String>[];
    final spots = <FlSpot>[];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = DateFormat('MM/dd').format(day);
      keys.add(key);
      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      final dayEntries = entries
          .where((e) => e.createdAt.isAfter(dayStart) && e.createdAt.isBefore(dayEnd))
          .toList();

      if (dayEntries.isNotEmpty) {
        final sum = dayEntries
            .map((e) => _emotionScore(e.emotionType) * e.intensity / 3)
            .reduce((a, b) => a + b);
        spots.add(FlSpot((6 - i).toDouble(), sum / dayEntries.length));
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '近7天愉悦度',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
              Text(
                '+ 积极  / - 消极',
                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: spots.isEmpty
                ? const Center(
                    child: Text('近7天没有记录', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  )
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 2,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: value == 0 ? const Color(0x44000000) : const Color(0x18000000),
                            strokeWidth: value == 0 ? 1 : 0.8,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            interval: 2,
                            getTitlesWidget: (value, meta) {
                              String label;
                              if (value == 2) {
                                label = '积极';
                              } else if (value == 0) {
                                label = '中性';
                              } else if (value == -2) {
                                label = '消极';
                              } else {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= keys.length) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(keys[idx], style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: AppTheme.primaryColor,
                          barWidth: 3,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, x, y, z) {
                              final c = spot.y >= 0 ? AppTheme.primaryColor : const Color(0xFFFF6B6B);
                              return FlDotCirclePainter(
                                radius: 4,
                                color: c,
                                strokeWidth: 2,
                                strokeColor: const Color(0xFFFFFFFF),
                              );
                            },
                          ),
                          belowBarData: BarAreaData(show: true, color: AppTheme.primaryColor.withAlpha(20)),
                        ),
                      ],
                      minX: 0,
                      maxX: 6,
                      minY: -4,
                      maxY: 4,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  double _emotionScore(EmotionType type) {
    switch (type) {
      case EmotionType.happy:
        return 2;
      case EmotionType.excited:
        return 1;
      case EmotionType.calm:
        return 1;
      case EmotionType.anxious:
        return -1;
      case EmotionType.sad:
        return -2;
      case EmotionType.angry:
        return -2;
    }
  }
}
