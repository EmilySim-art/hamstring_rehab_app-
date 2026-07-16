import 'package:flutter/material.dart';

import '../data/exercise_repository.dart';
import '../models/exercise.dart';

/// "오늘의 운동" 진행 화면에서 현재 몇 번째 운동을 하고 있는지 관리하는 Provider.
///
/// 화면에 들어올 때마다 [start]를 호출해 진행 상태를 초기화한다.
class WorkoutProvider extends ChangeNotifier {
  final ExerciseRepository _repository;

  WorkoutProvider(this._repository);

  List<Exercise> _routine = [];
  int _currentIndex = 0;

  List<Exercise> get routine => _routine;
  int get currentIndex => _currentIndex;
  Exercise get currentExercise => _routine[_currentIndex];
  bool get isLastExercise => _currentIndex == _routine.length - 1;
  bool get isFinished => _routine.isNotEmpty && _currentIndex >= _routine.length;
  double get progress =>
      _routine.isEmpty ? 0 : (_currentIndex) / _routine.length;

  void start() {
    _routine = _repository.getTodayRoutine();
    _currentIndex = 0;
    notifyListeners();
  }

  /// 현재 운동을 마치고 다음 운동으로 넘어간다. 마지막 운동이었다면 [isFinished]가 true가 된다.
  void completeCurrentExercise() {
    _currentIndex++;
    notifyListeners();
  }
}
