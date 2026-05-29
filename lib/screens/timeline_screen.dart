import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/emotion_provider.dart';
import '../utils/theme.dart';
import '../widgets/emotion_card.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('时间线'),
      ),
      child: SafeArea(
        child: Consumer<EmotionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CupertinoActivityIndicator());
          }

          if (provider.entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.tray, size: 52, color: AppTheme.textSecondary.withAlpha(100)),
                  const SizedBox(height: 12),
                  const Text('还没有记录', style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
                  const SizedBox(height: 4),
                  const Text('去记录你的第一条心情吧', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          final grouped = _groupByDate(provider.entries);

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: grouped.length,
            itemBuilder: (context, index) {
              final group = grouped[index];
              return _buildDateGroup(
                context,
                group['date'] as String,
                group['entries'] as List,
                provider,
              );
            },
          );
        },
      ),
      ),
    );
  }

  List<Map<String, dynamic>> _groupByDate(List entries) {
    final Map<String, List> map = {};
    for (final entry in entries) {
      final dateKey = DateFormat('yyyy-MM-dd').format(entry.createdAt);
      map.putIfAbsent(dateKey, () => []).add(entry);
    }

    return map.entries.map((e) {
      final d = DateTime.parse(e.key);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final date = DateTime(d.year, d.month, d.day);

      String label;
      if (date == today) {
        label = '今天';
      } else if (date == today.subtract(const Duration(days: 1))) {
        label = '昨天';
      } else {
        label = DateFormat('M月d日 EEEE', 'zh_CN').format(d);
      }

      return {'date': label, 'entries': e.value};
    }).toList();
  }

  Widget _buildDateGroup(
    BuildContext context,
    String date,
    List entries,
    EmotionProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            date,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
          ),
        ),
        ...entries.map((entry) => EmotionCard(
              entry: entry,
              onDelete: () => provider.deleteEntry(entry.id!),
            )),
      ],
    );
  }
}
