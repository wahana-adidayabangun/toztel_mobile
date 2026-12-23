import '../../../core/exports/core.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';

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
    if (widget.selectedRange != null && !_isPast(widget.selectedRange!.start)) {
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

  bool _isPast(DateTime day) {
    final now = DateTime.now();
    return day.isBefore(DateTime(now.year, now.month, now.day));
  }

  void _confirmSelection() {
    if (_checkIn == null || _checkOut == null) return;
    widget.onRangeSelected?.call(
      DateTimeRange(start: _checkIn!, end: _checkOut!),
    );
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
    if (_isPast(day)) return;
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
    }
  }

  Widget _buildMonthHeader(DateTime month, Color textColor) {
    return Text(
      '${_monthName(month.month)} ${month.year}',
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: textColor,
      ),
    );
  }

  Widget _buildWeekDays() {
    const weekDays = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: weekDays
            .map(
              (d) => Expanded(
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMonthGrid(DateTime month, Color textColor) {
    final days = _getDaysInMonth(month);

    return Column(
      children: List.generate(6, (rowIndex) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: List.generate(7, (colIndex) {
              final day = days[rowIndex * 7 + colIndex];
              return Expanded(child: _buildDay(day, month, textColor));
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDay(DateTime day, DateTime month, Color textColor) {
    // Tanggal dari bulan lain dikosongkan
    if (day.month != month.month) return const SizedBox(height: 42);

    final isPast = _isPast(day);
    final isStart = _isCheckIn(day);
    final isEnd = _isCheckOut(day);
    final isEdge = isStart || isEnd;
    final isInRange = _isInRange(day);
    final isToday = _isToday(day);
    final hasRange = _checkIn != null && _checkOut != null;
    final rangeColor = AppColors.primary.withValues(alpha: 0.12);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isPast ? null : () => _onDaySelected(day),
      child: SizedBox(
        height: 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pita penghubung antara check-in dan check-out
            if (isInRange || (isEdge && hasRange))
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      child: ColoredBox(
                        color: isStart ? Colors.transparent : rangeColor,
                      ),
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: isEnd ? Colors.transparent : rangeColor,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isEdge ? AppColors.primary : Colors.transparent,
                border: isToday && !isEdge
                    ? Border.all(color: AppColors.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                day.day.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isEdge || isToday
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: isPast
                      ? AppColors.muted.withValues(alpha: 0.4)
                      : (isEdge ? Colors.white : textColor),
                  decoration: isPast ? TextDecoration.lineThrough : null,
                  decorationColor: AppColors.muted.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return _isSameDay(day, now);
  }

  String _formatShort(DateTime? day) {
    if (day == null) return 'Pilih tanggal';
    return '${day.day} ${_shortMonthName(day.month)} ${day.year}';
  }

  // Widget _buildDateInfo(String label, DateTime? day, Color textColor) {
  //   return Expanded(
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Text(
  //           label,
  //           style: const TextStyle(fontSize: 12, color: AppColors.muted),
  //         ),
  //         const SizedBox(height: 2),
  //         Text(
  //           _formatShort(day),
  //           style: TextStyle(
  //             fontSize: 14,
  //             fontWeight: FontWeight.w700,
  //             color: day == null ? AppColors.muted : textColor,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildBottomBar(bool isDark, Color textColor) {
    final isComplete = _checkIn != null && _checkOut != null;
    // Dihitung dalam UTC agar tidak terpengaruh perubahan jam (DST)
    final nights = isComplete
        ? DateTime.utc(_checkOut!.year, _checkOut!.month, _checkOut!.day)
              .difference(
                DateTime.utc(_checkIn!.year, _checkIn!.month, _checkIn!.day),
              )
              .inDays
        : 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row(
            //   children: [
            //     _buildDateInfo('Check in', _checkIn, textColor),
            //     const SizedBox(width: 12),
            //     _buildDateInfo('Check out', _checkOut, textColor),
            //   ],
            // ),
            const SizedBox(height: 14),
            IgnorePointer(
              ignoring: !isComplete,
              child: Opacity(
                opacity: isComplete ? 1 : 0.45,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: CustomButton(
                    text: isComplete
                        ? 'Konfirmasi ($nights malam)'
                        : 'Konfirmasi Tanggal',
                    onPressed: _confirmSelection,
                    variant: CustomButtonVariant.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textLight : AppColors.ink;

    return Column(
      children: [
        _buildWeekDays(),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMonthHeader(_firstMonth, textColor),
                const SizedBox(height: 12),
                _buildMonthGrid(_firstMonth, textColor),
                const SizedBox(height: 24),
                _buildMonthHeader(_secondMonth, textColor),
                const SizedBox(height: 12),
                _buildMonthGrid(_secondMonth, textColor),
              ],
            ),
          ),
        ),
        _buildBottomBar(isDark, textColor),
      ],
    );
  }
}
