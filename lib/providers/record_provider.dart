import 'package:flutter/material.dart';

import '../data/record_repository.dart';

/// 운동 완료 기록, streak, 캘린더 표시용 날짜/통증/메모 목록을 관리하는 Provider.
class RecordProvider extends ChangeNotifier {
  final RecordRepository _repository;

  RecordProvider(this._repository);

  bool _isTodayCompleted = false;
  int _streak = 0;
  List<DateTime> _completedDates = [];
  Map<DateTime, int> _painLevels = {};
  Map<DateTime, String> _memos = {};

  bool get isTodayCompleted => _isTodayCompleted;
  int get streak => _streak;
  List<DateTime> get completedDates => _completedDates;

  /// 날짜(시분초 제거)별 통증 정도(0~10)
  Map<DateTime, int> get painLevels => _painLevels;

  /// 날짜별 컨디션 메모
  Map<DateTime, String> get memos => _memos;

  Future<void> refresh() async {
    _isTodayCompleted = await _repository.isTodayCompleted();
    _streak = await _repository.getCurrentStreak();
    _completedDates = await _repository.getAllCompletedDates();
    _painLevels = await _repository.getAllPainLevels();
    _memos = await _repository.getAllMemos();
    notifyListeners();
  }

  /// 오늘의 운동을 완료 처리하고, 함께 측정한 통증 정도와 메모를 기록한 뒤 상태를 갱신한다.
  Future<void> completeToday({required int painLevel, String memo = ''}) async {
    await _repository.markTodayCompleted(painLevel: painLevel, memo: memo);
    await refresh();
  }
}
