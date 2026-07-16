/// SharedPreferences에서 사용하는 키와 앱 전역 상수 모음
class PrefsKeys {
  PrefsKeys._();

  static const String reminderHour = 'reminder_hour';
  static const String reminderMinute = 'reminder_minute';
  static const String reminderEnabled = 'reminder_enabled';

  /// 운동 완료 기록: 'yyyy-MM-dd' 문자열 리스트로 저장
  static const String completedDates = 'completed_dates';

  /// 날짜별 통증 기록: {'yyyy-MM-dd': 0~10} 형태의 JSON 문자열로 저장
  static const String painLevels = 'pain_levels';

  /// 날짜별 컨디션 메모: {'yyyy-MM-dd': '메모 내용'} 형태의 JSON 문자열로 저장
  static const String memos = 'memos';
}

/// 통증 정도(NRS 0~10 척도) 관련 상수
class PainScale {
  PainScale._();

  static const int min = 0;
  static const int max = 10;
}

class NotificationConstants {
  NotificationConstants._();

  static const int dailyReminderId = 1001;
  static const String channelId = 'daily_rehab_reminder';
  static const String channelName = '재활 운동 알림';
  static const String channelDescription = '매일 정해진 시간에 재활 운동을 알려줍니다';

  /// 알림을 탭했을 때 오늘의 운동 화면으로 이동시키기 위한 payload
  static const String workoutPayload = 'open_today_workout';
}
