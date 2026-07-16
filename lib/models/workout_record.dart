/// 하루 운동 완료 기록 (날짜 단위)
class WorkoutRecord {
  final DateTime date;

  const WorkoutRecord({required this.date});

  /// 'yyyy-MM-dd' 형태로 저장/비교하기 위한 정규화된 날짜 키
  String get dateKey =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime parseKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
