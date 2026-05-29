import 'package:flutter/cupertino.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../providers/emotion_provider.dart';
import '../utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _reminderEnabled = prefs.getBool('reminder_enabled') ?? false;
    });
  }

  Future<void> _toggleReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_enabled', value);
    setState(() => _reminderEnabled = value);
  }

  Future<void> _exportData() async {
    setState(() => _isExporting = true);

    try {
      final provider = context.read<EmotionProvider>();
      final entries = await provider.getAllEntriesForExport();

      if (entries.isEmpty) {
        if (mounted) {
          showCupertinoDialog(
            context: context,
            builder: (ctx) => CupertinoAlertDialog(
              title: const Text('提示'),
              content: const Text('没有可导出的数据'),
              actions: [CupertinoDialogAction(child: const Text('好的'), onPressed: () => Navigator.pop(ctx))],
            ),
          );
        }
        return;
      }

      final rows = <List<String>>[
        ['日期', '情绪', '强度', '备注'],
        ...entries.map((e) => [
              DateFormat('yyyy-MM-dd HH:mm:ss').format(e.createdAt),
              e.emotionType.label,
              e.intensity.toString(),
              e.note,
            ]),
      ];

      final csv = const ListToCsvConverter().convert(rows);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/emotion_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv');
      await file.writeAsString(csv);

      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('导出成功'),
            content: Text('已导出到:\n${file.path}'),
            actions: [CupertinoDialogAction(child: const Text('好的'), onPressed: () => Navigator.pop(ctx))],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('导出失败'),
            content: Text('$e'),
            actions: [CupertinoDialogAction(child: const Text('好的'), onPressed: () => Navigator.pop(ctx))],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('设置'),
      ),
      child: SafeArea(
        child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const SizedBox(height: 8),
          _buildSection('提醒'),
          _buildReminderTile(),
          const SizedBox(height: 16),
          _buildSection('数据'),
          _buildExportTile(),
          const SizedBox(height: 16),
          _buildSection('关于'),
          _buildInfoTile(),
          const SizedBox(height: 32),
          const Center(child: Text('心晴 v1.0.0', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
          const SizedBox(height: 4),
          const Center(child: Text('用心记录每一天', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
          const SizedBox(height: 32),
        ],
      ),
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary, letterSpacing: -0.2),
      ),
    );
  }

  Widget _buildReminderTile() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('每日提醒', style: TextStyle(fontSize: 16, color: AppTheme.textPrimary)),
                  Text('到时通知你记录心情', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            CupertinoSwitch(
              value: _reminderEnabled,
              activeTrackColor: AppTheme.primaryColor,
              onChanged: _toggleReminder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportTile() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onPressed: _isExporting ? null : _exportData,
        child: Row(
          children: [
            const Icon(CupertinoIcons.square_arrow_down, color: AppTheme.primaryColor, size: 22),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('导出数据', style: TextStyle(fontSize: 16, color: AppTheme.textPrimary)),
                  Text('导出为 CSV 文件', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            if (_isExporting)
              const CupertinoActivityIndicator()
            else
              const Icon(CupertinoIcons.chevron_right, color: AppTheme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onPressed: _showPrivacyPolicy,
        child: Row(
          children: [
            const Icon(CupertinoIcons.shield, color: AppTheme.primaryColor, size: 22),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('隐私政策', style: TextStyle(fontSize: 16, color: AppTheme.textPrimary)),
                  Text('你的数据仅存储在本地', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_right, color: AppTheme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy() {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('隐私政策'),
        content: const SingleChildScrollView(
          child: Text(
            '心晴 - 隐私政策\n\n'
            '1. 数据存储\n'
            '所有情绪记录数据仅存储在您的设备本地，不会上传至任何服务器。\n\n'
            '2. 数据安全\n'
            '您的数据完全由您掌控。卸载应用将同时删除所有数据。\n\n'
            '3. 数据导出\n'
            '您可以随时将数据导出为 CSV 文件，便于备份或分析。\n\n'
            '4. 权限使用\n'
            '通知权限：仅用于每日提醒，您可随时关闭。\n\n'
            '如有任何问题，请联系开发者。',
            style: TextStyle(fontSize: 14, height: 1.6, color: AppTheme.textPrimary),
          ),
        ),
        actions: [
          CupertinoDialogAction(child: const Text('知道了'), onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}
