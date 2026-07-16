import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/exercise.dart';
import 'exercise_pose_illustration.dart';

/// 운동 하나의 애니메이션(GIF)과 카운트다운 타이머를 보여주는 카드.
///
/// 위젯이 새로 생성될 때(운동이 바뀔 때) 타이머가 처음부터 다시 시작되도록
/// 상위에서 exercise.id 를 key로 넘겨준다.
class ExerciseTimerCard extends StatefulWidget {
  final Exercise exercise;

  const ExerciseTimerCard({
    super.key,
    required this.exercise,
  });

  @override
  State<ExerciseTimerCard> createState() => _ExerciseTimerCardState();
}

class _ExerciseTimerCardState extends State<ExerciseTimerCard> {
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = true;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.exercise.durationSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _togglePause() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else if (_remainingSeconds > 0) {
      setState(() => _isRunning = true);
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final total = exercise.durationSeconds;
    final progress = total == 0 ? 1.0 : (total - _remainingSeconds) / total;
    final isDone = _remainingSeconds == 0;

    return Column(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(child: _buildAnimation(exercise)),
                  const SizedBox(height: 16),
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    exercise.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: _togglePause,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$_remainingSeconds',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Icon(
                    isDone
                        ? Icons.check
                        : (_isRunning ? Icons.pause : Icons.play_arrow),
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// GIF 애셋이 준비되면 그것을 보여주고, 아직 없다면(로드 실패) 운동 자세를
  /// 알아볼 수 있는 스틱 피겨 일러스트로 대체 표시한다.
  Widget _buildAnimation(Exercise exercise) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: AppColors.primaryLight,
        width: double.infinity,
        child: Image.asset(
          exercise.assetPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              ExercisePoseIllustration(pose: exercise.pose),
        ),
      ),
    );
  }
}
