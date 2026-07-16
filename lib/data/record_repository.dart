import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/workout_record.dart';

/// 운동 완료 기록을 SharedPreferences에 저장/조회하는 저장소.
///
/// 날짜는 'yyyy-MM-dd' 문자열 목록으로 저장한다. 기록량이 적고(하루 1건)
/// 단순 조회만 필요하므로 MVP에서는 sqflite 대신 SharedPreferences로 충분하다.
class RecordRepository {
  Future<Set<String>> _loadDateKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(PrefsKeys.completedDates) ?? []).toSet();
  }

  Future<void> _saveDateKeys(Set<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(PrefsKeys.completedDates, keys.toList());
  }

  Future<Map<String, int>> _loadPainLevels() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(PrefsKeys.painLevels);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> _savePainLevels(Map<String, int> levels) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefsKeys.painLevels, jsonEncode(levels));
  }

  Future<Map<String, String>> _loadMemos() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(PrefsKeys.memos);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as String));
  }

  Future<void> _saveMemos(Map<String, String> memos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefsKeys.memos, jsonEncode(memos));
  }

  /// 오늘 날짜를 완료 기록으로 저장하고, 함께 측정한 통증 정도(0~10)와
  /// 컨디션 메모를 기록한다. 메모가 비어 있으면 저장하지 않는다.
  Future<void> markTodayCompleted({
    required int painLevel,
    String memo = '',
  }) async {
    final record = WorkoutRecord(date: DateTime.now());

    final keys = await _loadDateKeys();
    keys.add(record.dateKey);
    await _saveDateKeys(keys);

    final painLevels = await _loadPainLevels();
    painLevels[record.dateKey] = painLevel;
    await _savePainLevels(painLevels);

    final trimmedMemo = memo.trim();
    if (trimmedMemo.isNotEmpty) {
      final memos = await _loadMemos();
      memos[record.dateKey] = trimmedMemo;
      await _saveMemos(memos);
    }
  }

  /// 특정 날짜의 통증 기록을 조회한다. 기록이 없으면 null.
  Future<int?> getPainLevel(DateTime date) async {
    final painLevels = await _loadPainLevels();
    return painLevels[WorkoutRecord(date: date).dateKey];
  }

  /// 캘린더에서 날짜별 색상 구분을 위한 전체 통증 기록
  Future<Map<DateTime, int>> getAllPainLevels() async {
    final painLevels = await _loadPainLevels();
    return painLevels.map(
      (key, value) => MapEntry(WorkoutRecord.parseKey(key), value),
    );
  }

  /// 캘린더 팝업에 보여줄 날짜별 컨디션 메모 전체
  Future<Map<DateTime, String>> getAllMemos() async {
    final memos = await _loadMemos();
    return memos.map(
      (key, value) => MapEntry(WorkoutRecord.parseKey(key), value),
    );
  }

  Future<bool> isTodayCompleted() async {
    final record = WorkoutRecord(date: DateTime.now());
    final keys = await _loadDateKeys();
    return keys.contains(record.dateKey);
  }

  /// 캘린더에 표시할 전체 완료 날짜 목록
  Future<List<DateTime>> getAllCompletedDates() async {
    final keys = await _loadDateKeys();
    return keys.map(WorkoutRecord.parseKey).toList()
      ..sort((a, b) => b.compareTo(a));
  }

  /// 오늘 기준으로 며칠 연속 운동했는지 계산한다.
  /// 오늘 기록이 없으면 어제까지의 연속 기록을 반환한다(오늘 아직 안 했을 뿐일 수 있으므로).
  Future<int> getCurrentStreak() async {
    final keys = await _loadDateKeys();
    if (keys.isEmpty) return 0;

    var cursor = DateTime.now();
    var cursorKey = WorkoutRecord(date: cursor).dateKey;

    // 오늘 기록이 없으면 어제부터 세기 시작
    if (!keys.contains(cursorKey)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int streak = 0;
    while (true) {
      final key = WorkoutRecord(date: cursor).dateKey;
      if (!keys.contains(key)) break;
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
