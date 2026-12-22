import '../../../core/exports/core.dart';

import '../../../core/theme/app_colors.dart';

class CalendarWidget extends ConsumerStatefulWidget {
  final DateTimeRange? selectedRange;
  final void Function(DateTimeRange? range)? onRangeSelected;

  const CalendarWidget({super.key, this.selectedRange, this.onRangeSelected});

  @override
  ConsumerState<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends ConsumerState<CalendarWidget> {
  late DateTime _firstMonth;
  late DateTime _secondMonth;

  DateTime? _checkIn;
  DateTime? _checkOut;

  @override
  void initState() {
    super.initState();
    _firstMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _secondMonth = DateTime(DateTime.now().year, DateTime.now().month + 1, 1);
    if (widget.selectedRange != null) {
      _checkIn = widget.selectedRange!.start;
      _checkOut = widget.selectedRange!.end;
    }
  }

  List<DateTime> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startOffset = firstDay.weekday % 7;
    final days = <DateTime>[];
    for (
      var i = -startOffset;
      i < lastDay.day + (42 - startOffset - lastDay.day);
      i++
    ) {
      days.add(firstDay.add(Duration(days: i)));
    }
    return days;
  }

  bool _isSelected(DateTime day) {
    if (_checkIn == null || _checkOut == null) return false;
    return !day.isBefore(_checkIn!) && !day.isAfter(_checkOut!);
  }

  bool _isCheckIn(DateTime day) =>
      _checkIn != null && _isSameDay(day, _checkIn!);

  bool _isCheckOut(DateTime day) =>
      _checkOut != null && _isSameDay(day, _checkOut!);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInRange(DateTime day) {
    if (_checkIn == null || _checkOut == null) return false;
    return day.isAfter(_checkIn!) && day.isBefore(_checkOut!);
  }

  String _monthName(int month) {
    const names = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return names[month];
  }

  String _shortMonthName(int month) {
    const names = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[month];
  }

  void _onDaySelected(DateTime day) {
    if (_checkIn == null || (_checkIn != null && _checkOut != null)) {
      setState(() {
        _checkIn = day;
        _checkOut = null;
      });
    } else {
      if (day.isBefore(_checkIn!)) {
        setState(() {
          _checkOut = _checkIn;
          _checkIn = day;
        });
      } else if (day.isAfter(_checkIn!)) {
        setState(() {
          _checkOut = day;
        });
      }
      if (_checkIn != null && _checkOut != null) {
        widget.onRangeSelected?.call(
          DateTimeRange(start: _checkIn!, end: _checkOut!),
        );
      }
    }
  }

  Widget _buildMonthHeader(DateTime month) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_monthName(month.month)} ${month.year}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final days = _getDaysInMonth(month);
    final weekDays = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    return Column(
      children: [
        Row(
          children: weekDays
              .map(
                (d) => Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        ...List.generate(6, (rowIndex) {
          return Row(
            children: List.generate(7, (colIndex) {
              final day = days[rowIndex * 7 + colIndex];
              final isSameMonth = day.month == month.month;
              final isSelected = _isSelected(day);
              final isCheckIn = _isCheckIn(day);
              final isCheckOut = _isCheckOut(day);
              final isInRange = _isInRange(day);
              final isToday = _isToday(day);

              return Expanded(
                child: GestureDetector(
                  onTap: isSameMonth ? () => _onDaySelected(day) : null,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _getDayColor(isSelected, isInRange,
                            isCheckIn, isCheckOut, isToday),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          day.day.toString(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: _getDayTextColor(
                              isSelected,
                              isCheckIn,
                              isCheckOut,
                              isSameMonth,
                              isToday,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Color _getDayColor(
    bool isSelected,
    bool isInRange,
    bool isCheckIn,
    bool isCheckOut,
    bool isToday,
  ) {
    if (isSelected) return AppColors.primary;
    if (isInRange) return AppColors.primary.withValues(alpha: 0.1);
    if (isCheckIn || isCheckOut) return AppColors.primary.withValues(alpha: 0.15);
    return Colors.transparent;
  }

  Color _getDayTextColor(
    bool isSelected,
    bool isCheckIn,
    bool isCheckOut,
    bool isSameMonth,
    bool isToday,
  ) {
    if (isSelected || isCheckIn || isCheckOut) return Colors.white;
    if (isToday) return AppColors.primary;
    return isSameMonth ? AppColors.ink : AppColors.divider;
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return _isSameDay(day, now);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(_firstMonth),
            const SizedBox(height: 16),
            _buildMonthGrid(_firstMonth),
            const SizedBox(height: 32),
            _buildMonthHeader(_secondMonth),
            const SizedBox(height: 16),
            _buildMonthGrid(_secondMonth),
            const SizedBox(height: 24),
            if (_checkIn != null && _checkOut != null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_checkIn!.day} ${_shortMonthName(_checkIn!.month)} ${_checkIn!.year} – ${_checkOut!.day} ${_shortMonthName(_checkOut!.month)} ${_checkOut!.year}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textLight : AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
