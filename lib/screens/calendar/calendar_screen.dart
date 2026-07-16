import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/pain_utils.dart';
import '../../providers/record_provider.dart';

/// 운동을 완료한 날짜와, 그날의 통증 정도를 캘린더에서 확인하는 화면.
/// 날짜 칸 아래쪽을 통증 정도(초록: 약함 / 주황: 보통 / 빨강: 심함) 색으로 채우고,
/// 날짜를 탭하면 그날 기록한 컨디션을 팝업으로 보여준다.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int? _painLevelOn(Map<DateTime, int> painLevels, DateTime day) {
    for (final entry in painLevels.entries) {
      if (_isSameDay(entry.key, day)) return entry.value;
    }
    return null;
  }

  String? _memoOn(Map<DateTime, String> memos, DateTime day) {
    for (final entry in memos.entries) {
      if (_isSameDay(entry.key, day)) return entry.value;
    }
    return null;
  }

  /// 날짜를 탭했을 때 그날 남긴 컨디션 메모를 팝업으로 보여준다.
  void _showDayDetailDialog(
    BuildContext context,
    DateTime day, {
    required bool hasRecord,
    required String? memo,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${day.month}월 ${day.day}일'),
        content: !hasRecord
            ? const Text('이 날에는 운동 기록이 없어요')
            : Text(
                (memo == null || memo.isEmpty) ? '작성한 메모가 없어요' : memo,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  /// 날짜 숫자는 위쪽에, 그 아래 남은 칸 전체를 통증 색으로 채운 셀 위젯
  Widget _buildDayCell(
    DateTime day, {
    required Map<DateTime, int> painLevels,
    required List<DateTime> completedDates,
    required bool isToday,
    required bool isSelected,
  }) {
    final hasRecord = completedDates.any((d) => _isSameDay(d, day));
    final pain = hasRecord ? (_painLevelOn(painLevels, day) ?? 0) : null;
    final fillColor = hasRecord ? PainUtils.colorFor(pain!) : null;

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border.all(color: AppColors.primaryDark, width: 2)
            : isToday
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Column(
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 13,
              fontWeight:
                  isToday || isSelected ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final record = context.watch<RecordProvider>();
    final completedDates = record.completedDates;
    final painLevels = record.painLevels;
    final memos = record.memos;
    final today = DateTime.now();

    Widget dayCell(DateTime day, {required bool isSelected}) =>
        _buildDayCell(
          day,
          painLevels: painLevels,
          completedDates: completedDates,
          isToday: _isSameDay(day, today),
          isSelected: isSelected,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('운동 캘린더')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TableCalendar(
                    firstDay: DateTime.now().subtract(const Duration(days: 365)),
                    lastDay: DateTime.now().add(const Duration(days: 1)),
                    focusedDay: _focusedDay,
                    rowHeight: 56,
                    onPageChanged: (day) => setState(() => _focusedDay = day),
                    selectedDayPredicate: (day) =>
                        _selectedDay != null && _isSameDay(day, _selectedDay!),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                      final hasRecord =
                          completedDates.any((d) => _isSameDay(d, selected));
                      _showDayDetailDialog(
                        context,
                        selected,
                        hasRecord: hasRecord,
                        memo: _memoOn(memos, selected),
                      );
                    },
                    calendarFormat: CalendarFormat.month,
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) =>
                          dayCell(day, isSelected: false),
                      todayBuilder: (context, day, focusedDay) =>
                          dayCell(day, isSelected: false),
                      selectedBuilder: (context, day, focusedDay) =>
                          dayCell(day, isSelected: true),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Wrap(
                spacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _LegendDot(color: AppColors.primary, label: '약한 통증'),
                  _LegendDot(color: AppColors.warning, label: '보통 통증'),
                  _LegendDot(color: AppColors.danger, label: '심한 통증'),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '총 ${completedDates.length}일 운동 완료',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
