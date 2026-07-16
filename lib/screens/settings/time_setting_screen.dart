import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/settings_provider.dart';

/// 매일 재활 운동을 알려줄 시간을 설정하는 화면
class TimeSettingScreen extends StatelessWidget {
  const TimeSettingScreen({super.key});

  Future<void> _pickTime(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final picked = await showTimePicker(
      context: context,
      initialTime: settings.reminderTime,
    );
    if (picked != null) {
      await settings.updateReminderTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final time = settings.reminderTime;
    final label =
        '${time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod}:${time.minute.toString().padLeft(2, '0')} ${time.period == DayPeriod.am ? '오전' : '오후'}';

    return Scaffold(
      appBar: AppBar(title: const Text('알림 설정')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  title: const Text('매일 알림 받기'),
                  subtitle: const Text('설정한 시간에 재활 운동을 알려드려요'),
                  activeThumbColor: AppColors.primary,
                  value: settings.reminderEnabled,
                  onChanged: (value) => settings.setReminderEnabled(value),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: const Icon(Icons.alarm, color: AppColors.primary),
                  title: const Text('알림 시간'),
                  trailing: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onTap:
                      settings.reminderEnabled ? () => _pickTime(context) : null,
                  enabled: settings.reminderEnabled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
