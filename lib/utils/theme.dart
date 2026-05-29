import 'package:flutter/cupertino.dart';
import '../models/emotion_type.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color background = Color(0xFFF2F2F7);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color separator = Color(0xFFC6C6C8);

  static Color emotionColor(EmotionType type) {
    switch (type) {
      case EmotionType.happy:
        return const Color(0xFFFFC107);
      case EmotionType.calm:
        return const Color(0xFF34C759);
      case EmotionType.sad:
        return const Color(0xFF007AFF);
      case EmotionType.anxious:
        return const Color(0xFFFF9500);
      case EmotionType.angry:
        return const Color(0xFFFF3B30);
      case EmotionType.excited:
        return const Color(0xFFAF52DE);
    }
  }
}
