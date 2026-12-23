import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/location_search_widget.dart';
import '../../../core/widgets/calendar_widget.dart';
import '../../../core/widgets/guest_room_widget.dart';
import '../../results/models/result_model.dart';

class FormWidget extends ConsumerStatefulWidget {
  const FormWidget({super.key});

  @override
  ConsumerState<FormWidget> createState() => _FormWidgetState();
}

class _FormWidgetState extends ConsumerState<FormWidget> {
  String _location = '';
  DateTimeRange? _dateRange;
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;

  Widget _buildSheetHeader({
    required BuildContext context,
    required String title,
    required VoidCallback onClose,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardDark
            : AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.divider.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openLocationSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildSheetContainer(
          context: context,
          title: 'Mau Menginap Dimana?',
          onClose: () => Navigator.pop(context),
          child: LocationSearchWidget(
            initialLocation: _location,
            onLocationSelected: (loc) => Navigator.pop(context, loc),
          ),
        );
      },
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _location = result);
    }
  }

  Future<void> _openCalendarSheet() async {
    final result = await showModalBottomSheet<DateTimeRange>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildSheetContainer(
          context: context,
          title: 'Pilih Tanggal',
          onClose: () => Navigator.pop(context),
          child: CalendarWidget(
            selectedRange: _dateRange,
            onRangeSelected: (range) => Navigator.pop(context, range),
          ),
        );
      },
    );
    if (result != null) {
      setState(() => _dateRange = result);
    }
  }

  Future<void> _openGuestRoomSheet() async {
    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildSheetContainer(
          context: context,
          title: 'Tamu & Kamar',
          onClose: () => Navigator.pop(context),
          child: GuestRoomWidget(
            onChanged: (rooms, adults, children) => Navigator.pop(context, {
              'rooms': rooms,
              'adults': adults,
              'children': children,
            }),
          ),
        );
      },
    );
    if (result != null) {
      setState(() {
        _rooms = result['rooms'] ?? _rooms;
        _adults = result['adults'] ?? _adults;
        _children = result['children'] ?? _children;
      });
    }
  }

  Widget _buildSheetContainer({
    required BuildContext context,
    required String title,
    required VoidCallback onClose,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSheetHeader(context: context, title: title, onClose: onClose),
          Expanded(child: child),
        ],
      ),
    );
  }

  String _formatDateRange() {
    if (_dateRange == null) return 'Pilih tanggal';
    const months = [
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
    return '${_dateRange!.start.day} ${months[_dateRange!.start.month]} ${_dateRange!.start.year} – ${_dateRange!.end.day} ${months[_dateRange!.end.month]} ${_dateRange!.end.year}';
  }

  String _formatGuestRoom() {
    return '$_rooms Kamar, $_adults Dewasa, $_children Anak';
  }

  Widget _buildSearchField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    required bool isPlaceholder,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(18);

    return Material(
      color: isDark ? AppColors.dark : AppColors.background,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value.isEmpty ? label : value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isPlaceholder
                            ? FontWeight.w500
                            : FontWeight.w700,
                        color: isPlaceholder
                            ? AppColors.muted
                            : (isDark ? AppColors.textLight : AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSearchField(
          label: 'Lokasi',
          value: _location.isEmpty ? 'Masukkan lokasi' : _location,
          icon: Icons.location_on_rounded,
          onTap: _openLocationSheet,
          isPlaceholder: _location.isEmpty,
        ),
        const SizedBox(height: 12),
        _buildSearchField(
          label: 'Tanggal',
          value: _dateRange == null
              ? 'Check in - Check out'
              : _formatDateRange(),
          icon: Icons.calendar_today_rounded,
          onTap: _openCalendarSheet,
          isPlaceholder: _dateRange == null,
        ),
        const SizedBox(height: 12),
        _buildSearchField(
          label: 'Tamu & Kamar',
          value: _formatGuestRoom(),
          icon: Icons.people_rounded,
          onTap: _openGuestRoomSheet,
          isPlaceholder: false,
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: CustomButton(
            text: 'Cari',
            onPressed: () {
              final params = ResultSearchParams(
                location: _location.isNotEmpty ? _location : '',
                checkIn: _dateRange?.start != null
                    ? '${_dateRange!.start.year}-${_dateRange!.start.month.toString().padLeft(2, '0')}-${_dateRange!.start.day.toString().padLeft(2, '0')}'
                    : '',
                checkOut: _dateRange?.end != null
                    ? '${_dateRange!.end.year}-${_dateRange!.end.month.toString().padLeft(2, '0')}-${_dateRange!.end.day.toString().padLeft(2, '0')}'
                    : '',
                rooms: _rooms,
                adults: _adults,
                children: _children,
              );
              context.push('/results', extra: params);
            },
            variant: CustomButtonVariant.primary,
          ),
        ),
      ],
    );
  }
}
