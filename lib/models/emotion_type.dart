enum EmotionType {
  happy,
  calm,
  sad,
  anxious,
  angry,
  excited;

  String get label {
    switch (this) {
      case EmotionType.happy:
        return '开心';
      case EmotionType.calm:
        return '平静';
      case EmotionType.sad:
        return '难过';
      case EmotionType.anxious:
        return '焦虑';
      case EmotionType.angry:
        return '愤怒';
      case EmotionType.excited:
        return '兴奋';
    }
  }

  String get emoji {
    switch (this) {
      case EmotionType.happy:
        return '😊';
      case EmotionType.calm:
        return '😌';
      case EmotionType.sad:
        return '😢';
      case EmotionType.anxious:
        return '😰';
      case EmotionType.angry:
        return '😡';
      case EmotionType.excited:
        return '😆';
    }
  }

  String get dbValue => name;

  static EmotionType fromDb(String value) {
    return EmotionType.values.firstWhere((e) => e.name == value);
  }
}
