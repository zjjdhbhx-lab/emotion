import 'package:flutter/cupertino.dart';
import '../utils/theme.dart';

class IntensitySlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const IntensitySlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '情绪强度',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
            ),
            Text(
              _intensityLabel(value),
              style: const TextStyle(fontSize: 14, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(5, (i) {
            final level = i + 1;
            final isActive = level <= value;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 4 ? 0 : 6),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(level),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    height: 36,
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.primaryColor : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$level',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isActive ? const Color(0xFFFFFFFF) : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('轻微', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              Text('强烈', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  String _intensityLabel(int v) {
    switch (v) {
      case 1:
        return '轻微';
      case 2:
        return '有点';
      case 3:
        return '适中';
      case 4:
        return '较强';
      case 5:
        return '非常强烈';
      default:
        return '';
    }
  }
}
