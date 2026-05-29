import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/emotion_type.dart';
import '../models/emotion_entry.dart';
import '../providers/emotion_provider.dart';
import '../utils/theme.dart';
import '../widgets/emotion_picker.dart';
import '../widgets/intensity_slider.dart';
import '../widgets/emotion_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  EmotionType? _selectedType;
  int _intensity = 3;
  final _noteController = TextEditingController();
  bool _showInput = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 6) return '夜深了';
    if (hour < 12) return '早上好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  String get _dateStr {
    final now = DateTime.now();
    return DateFormat('M月d日 EEEE', 'zh_CN').format(now);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('心晴'),
        trailing: Consumer<EmotionProvider>(
          builder: (context, provider, _) {
            final hasToday = provider.todayEntries.isNotEmpty;
            if (!hasToday || _showInput) return const SizedBox.shrink();
            return CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => setState(() => _showInput = true),
              child: const Icon(CupertinoIcons.add_circled_solid, size: 28),
            );
          },
        ),
      ),
      child: SafeArea(
        child: Consumer<EmotionProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CupertinoActivityIndicator());
            }

            final todayEntries = provider.todayEntries;

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildGreetingCard(),
                if (todayEntries.isNotEmpty && !_showInput)
                  ..._buildTodayList(todayEntries, provider)
                else
                  _buildCheckInCard(provider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGreetingCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF8B83FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_greeting 👋',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF)),
          ),
          const SizedBox(height: 2),
          Text(
            _dateStr,
            style: const TextStyle(fontSize: 14, color: Color(0xB3FFFFFF)),
          ),
          const SizedBox(height: 6),
          Text(
            '今天感觉怎么样？记录你的心情吧',
            style: const TextStyle(fontSize: 14, color: Color(0xCCFFFFFF)),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckInCard(EmotionProvider provider) {
    final canSave = _selectedType != null;
    final canCancel = provider.todayEntries.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '选择你的情绪',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                if (canCancel)
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 0,
                    onPressed: _cancelInput,
                    child: const Text('取消', style: TextStyle(fontSize: 15, color: AppTheme.textSecondary)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            EmotionPicker(
              selected: _selectedType,
              onChanged: (type) => setState(() => _selectedType = type),
            ),
            if (_selectedType != null) ...[
              const SizedBox(height: 24),
              IntensitySlider(
                value: _intensity,
                onChanged: (v) => setState(() => _intensity = v),
              ),
              const SizedBox(height: 20),
              CupertinoTextField(
                controller: _noteController,
                maxLines: 3,
                placeholder: '有什么想说的吗？（可选）',
                placeholderStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onPressed: canSave ? () => _saveEntry(provider) : null,
                  child: const Text(
                    '记录心情',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF), fontSize: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTodayList(List<EmotionEntry> entries, EmotionProvider provider) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Text(
          '今日心情 · ${entries.length} 条',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
        ),
      ),
      ...entries.map((entry) => EmotionCard(
            entry: entry,
            onDelete: () => provider.deleteEntry(entry.id!),
          )),
    ];
  }

  void _cancelInput() {
    _noteController.clear();
    setState(() {
      _selectedType = null;
      _intensity = 3;
      _showInput = false;
    });
  }

  Future<void> _saveEntry(EmotionProvider provider) async {
    if (_selectedType == null) return;
    final saved = _selectedType!;

    await provider.addEntry(
      emotionType: saved,
      intensity: _intensity,
      note: _noteController.text.trim(),
    );

    _noteController.clear();
    setState(() {
      _selectedType = null;
      _intensity = 3;
      _showInput = false;
    });

    if (mounted) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('已记录'),
          content: Text('${saved.emoji} ${saved.label}'),
          actions: [
            CupertinoDialogAction(
              child: const Text('好的'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
    }
  }
}
