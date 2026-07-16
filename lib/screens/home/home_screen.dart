import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/record_provider.dart';
import '../calendar/calendar_screen.dart';
import '../settings/time_setting_screen.dart';
import '../widgets/primary_button.dart';
import '../widgets/streak_badge.dart';
import '../workout/workout_screen.dart';

/// 홈 화면: 오늘의 운동 상태, streak, 주요 진입점(운동 시작/설정/캘린더)을 보여준다.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // 화면이 처음 그려진 뒤 기록/streak을 불러온다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecordProvider>().refresh();
    });
  }

  Future<void> _openWorkout() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WorkoutScreen()),
    );
    if (mounted) {
      context.read<RecordProvider>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = context.watch<RecordProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 재활'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            tooltip: '캘린더',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CalendarScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: '알림 설정',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TimeSettingScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              StreakBadge(streak: record.streak),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        record.isTodayCompleted
                            ? Icons.check_circle
                            : Icons.self_improvement,
                        size: 96,
                        color: record.isTodayCompleted
                            ? AppColors.primary
                            : AppColors.primaryDark.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        record.isTodayCompleted
                            ? '오늘의 재활 운동을\n완료했어요!'
                            : '오늘의 재활 운동을\n아직 시작하지 않았어요',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: record.isTodayCompleted ? '오늘 운동 다시 하기' : '오늘의 운동 시작하기',
                icon: Icons.play_arrow_rounded,
                onPressed: _openWorkout,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
