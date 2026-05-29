import 'package:flutter/foundation.dart';
import '../models/emotion_entry.dart';
import '../models/emotion_type.dart';
import '../services/database_service.dart';

class EmotionProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<EmotionEntry> _entries = [];
  EmotionEntry? _todayEntry;
  bool _isLoading = false;

  List<EmotionEntry> get entries => _entries;
  EmotionEntry? get todayEntry => _todayEntry;
  bool get isLoading => _isLoading;

  List<EmotionEntry> get todayEntries {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return _entries.where((e) => !e.createdAt.isBefore(start)).toList();
  }

  Future<void> loadEntries() async {
    _isLoading = true;
    notifyListeners();

    try {
      _entries = await _db.getAllEntries();
      _todayEntry = await _db.getTodayEntry();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry({
    required EmotionType emotionType,
    required int intensity,
    required String note,
  }) async {
    final entry = EmotionEntry(
      emotionType: emotionType,
      intensity: intensity,
      note: note,
      createdAt: DateTime.now(),
    );

    final id = await _db.insertEntry(entry);
    final savedEntry = entry.copyWith(id: id);

    _entries.insert(0, savedEntry);
    _todayEntry = savedEntry;
    notifyListeners();
  }

  Future<void> deleteEntry(int id) async {
    await _db.deleteEntry(id);
    _entries.removeWhere((e) => e.id == id);

    if (_todayEntry?.id == id) {
      _todayEntry = null;
    }

    notifyListeners();
  }

  Future<void> refreshToday() async {
    _todayEntry = await _db.getTodayEntry();
    notifyListeners();
  }

  List<EmotionEntry> getEntriesByDateRange(DateTime start, DateTime end) {
    return _entries.where((e) {
      return e.createdAt.isAfter(start) && e.createdAt.isBefore(end);
    }).toList();
  }

  Map<EmotionType, int> getEmotionStats(List<EmotionEntry> source) {
    final map = <EmotionType, int>{};
    for (final entry in source) {
      map[entry.emotionType] = (map[entry.emotionType] ?? 0) + 1;
    }
    return map;
  }

  Future<List<EmotionEntry>> getAllEntriesForExport() async {
    return await _db.getAllEntriesForExport();
  }
}
