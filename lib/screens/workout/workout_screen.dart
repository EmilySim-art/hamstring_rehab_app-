import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/exercise_repository.dart';
import '../../providers/record_provider.dart';
import '../../providers/workout_provider.dart';
import '../widgets/pain_scale_slider.dart';
import '../widgets/primary_button.dart';
import 'widgets/exercise_timer_card.dart';

/// 오늘의 재활 운동을 순서대로 진행하는 화면.
/// 알림을 탭했을 때도 이 화면으로 바로 진입한다.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WorkoutProvider(const ExerciseRepository())..start(),
      child: const _WorkoutView(),
    );
  }
}

class _WorkoutView extends StatelessWidget {
  const _WorkoutView();

  void _handleNext(BuildContext context) {
    final workout = context.read<WorkoutProvider>();

    if (workout.isLastExercise) {
      _showCompletionDialog(context);
    } else {
      workout.completeCurrentExercise();
    }
  }

  /// 운동을 마친 뒤 오늘의 통증 정도와 컨디션 메모를 물어보고, 완료 기록과 함께 저장한다.
  void _showCompletionDialog(BuildContext context) {
    int painLevel = 0;
    final memoController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('수고하셨어요! 🎉'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '오늘의 재활 운동을 모두 완료했어요.\n오늘 햄스트링은 얼마나 아팠나요?',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              PainScaleSlider(onChanged: (value) => painLevel = value),
              const SizedBox(height: 12),
              TextField(
                controller: memoController,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: '오늘 컨디션 메모 (선택)',
                  hintText: '예: 스트레칭할 때 뒤쪽이 당겼어요',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await context.read<RecordProvider>().completeToday(
                    painLevel: painLevel,
                    memo: memoController.text,
                  );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(); // 다이얼로그 닫기
              }
              if (context.mounted) {
                Navigator.of(context).pop(); // 운동 화면 닫고 홈으로
              }
            },
            child: const Text('저장하고 완료'),
          ),
        ],
      ),
    ).then((_) => memoController.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final workout = context.watch<WorkoutProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('${workout.currentIndex + 1} / ${workout.routine.length}'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: workout.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ExerciseTimerCard(
                  key: ValueKey(workout.currentExercise.id),
                  exercise: workout.currentExercise,
                ),
              ),
              PrimaryButton(
                label: workout.isLastExercise ? '운동 완료' : '다음 운동',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => _handleNext(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
