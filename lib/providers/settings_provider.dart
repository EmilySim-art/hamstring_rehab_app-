import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../services/notification_service.dart';

/// 알림(재활 운동 리마인더) 시간 설정을 관리하는 Provider.
///
/// 값이 바뀔 때마다 SharedPreferences에 저장하고, NotificationService를 통해
/// 매일 알림을 다시 스케줄링한다.
class SettingsProvider extends ChangeNotifier {
  final NotificationService _notificationService;

  SettingsProvider(this._notificationService);

  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _reminderEnabled = true;
  bool _isLoaded = false;

  TimeOfDay get reminderTime => _reminderTime;
  bool get reminderEnabled => _reminderEnabled;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final hour = prefs.getInt(PrefsKeys.reminderHour) ?? 9;
    final minute = prefs.getInt(PrefsKeys.reminderMinute) ?? 0;
    _reminderEnabled = prefs.getBool(PrefsKeys.reminderEnabled) ?? true;
    _reminderTime = TimeOfDay(hour: hour, minute: minute);
    _isLoaded = true;
    notifyListeners();

    if (_reminderEnabled) {
      await _notificationService.scheduleDailyReminder(_reminderTime);
    }
  }

  Future<void> updateReminderTime(TimeOfDay time) async {
    _reminderTime = time;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(PrefsKeys.reminderHour, time.hour);
    await prefs.setInt(PrefsKeys.reminderMinute, time.minute);

    if (_reminderEnabled) {
      await _notificationService.scheduleDailyReminder(time);
    }
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _reminderEnabled = enabled;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefsKeys.reminderEnabled, enabled);

    if (enabled) {
      await _notificationService.scheduleDailyReminder(_reminderTime);
    } else {
      await _notificationService.cancelDailyReminder();
    }
  }
}
