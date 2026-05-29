import 'emotion_type.dart';

class EmotionEntry {
  final int? id;
  final EmotionType emotionType;
  final int intensity;
  final String note;
  final DateTime createdAt;

  const EmotionEntry({
    this.id,
    required this.emotionType,
    required this.intensity,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'emotion_type': emotionType.dbValue,
      'intensity': intensity,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory EmotionEntry.fromMap(Map<String, dynamic> map) {
    return EmotionEntry(
      id: map['id'] as int?,
      emotionType: EmotionType.fromDb(map['emotion_type'] as String),
      intensity: map['intensity'] as int,
      note: (map['note'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  EmotionEntry copyWith({
    int? id,
    EmotionType? emotionType,
    int? intensity,
    String? note,
    DateTime? createdAt,
  }) {
    return EmotionEntry(
      id: id ?? this.id,
      emotionType: emotionType ?? this.emotionType,
      intensity: intensity ?? this.intensity,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
