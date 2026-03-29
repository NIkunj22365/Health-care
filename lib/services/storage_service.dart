import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/daily_log_model.dart';

class StorageService {
  static const _boxName = 'nutrition_box';
  static const _logsKey = 'daily_logs';
  static const _goalKey = 'calorie_goal';
  static const _freqKey = 'food_frequency';

  Box<dynamic>? _box;

  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  int getCalorieGoal() {
    return _box?.get(_goalKey) as int? ?? 2000;
  }

  Future<void> setCalorieGoal(int goal) async {
    await _box?.put(_goalKey, goal);
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DailyLogModel loadDay(DateTime day) {
    final key = _dateKey(day);
    final raw = _box?.get(_logsKey) as String?;
    if (raw == null || raw.isEmpty) {
      return DailyLogModel.empty(key, getCalorieGoal());
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final dayJson = map[key] as Map<String, dynamic>?;
      if (dayJson == null) {
        return DailyLogModel.empty(key, getCalorieGoal());
      }
      return DailyLogModel.fromJson(dayJson);
    } catch (_) {
      return DailyLogModel.empty(key, getCalorieGoal());
    }
  }

  Future<void> saveDay(DailyLogModel log) async {
    final raw = _box?.get(_logsKey) as String? ?? '{}';
    Map<String, dynamic> map;
    try {
      map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      map = {};
    }
    map[log.dateKey] = log.toJson();
    await _box?.put(_logsKey, jsonEncode(map));
  }

  Future<void> recordFoodUsage(String foodName) async {
    final n = foodName.trim().toLowerCase();
    if (n.isEmpty) return;
    final raw = _box?.get(_freqKey) as String? ?? '{}';
    Map<String, dynamic> freq;
    try {
      freq = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      freq = {};
    }
    freq[n] = (freq[n] as int? ?? 0) + 1;
    await _box?.put(_freqKey, jsonEncode(freq));
  }

  List<String> getFrequentFoodNames({int limit = 8}) {
    final raw = _box?.get(_freqKey) as String?;
    if (raw == null || raw.isEmpty) return [];
    try {
      final freq = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final entries = freq.entries.toList()
        ..sort((a, b) => (b.value as int).compareTo(a.value as int));
      return entries.take(limit).map((e) => e.key).toList();
    } catch (_) {
      return [];
    }
  }
}
