import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';

class GuestRoomWidget extends ConsumerStatefulWidget {
  final void Function(int rooms, int adults, int children)? onChanged;

  const GuestRoomWidget({super.key, this.onChanged});

  @override
  ConsumerState<GuestRoomWidget> createState() => _GuestRoomWidgetState();
}

class _GuestRoomWidgetState extends ConsumerState<GuestRoomWidget> {
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;

  void _increment(int field) {
    setState(() {
      switch (field) {
        case 0:
          _rooms++;
          break;
        case 1:
          _adults++;
          break;
        case 2:
          _children++;
          break;
      }
      widget.onChanged?.call(_rooms, _adults, _children);
    });
  }

  void _decrement(int field) {
    setState(() {
      switch (field) {
        case 0:
          if (_rooms > 1) _rooms--;
          break;
        case 1:
          if (_adults > 1) _adults--;
          break;
        case 2:
          if (_children > 0) _children--;
          break;
      }
      widget.onChanged?.call(_rooms, _adults, _children);
    });
  }

  Widget _buildField({
    required String label,
    required int value,
    required int index,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.fieldDark : AppColors.fieldLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CounterButton(
            icon: MingCuteIcons.mgc_delete_line,
            onPressed: () => _decrement(index),
            isDark: isDark,
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Inter',
              ),
            ),
          ),
          const SizedBox(width: 12),
          _CounterButton(
            icon: MingCuteIcons.mgc_add_line,
            onPressed: () => _increment(index),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tamu & Kamar',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        _buildLabelRow('Kamar', _rooms, 0, isDark),
        const SizedBox(height: 16),
        _buildLabelRow('Dewasa', _adults, 1, isDark),
        const SizedBox(height: 16),
        _buildLabelRow('Anak-Anak', _children, 2, isDark),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: CustomButton(
            text: 'Selesai',
            onPressed: () {
              widget.onChanged?.call(_rooms, _adults, _children);
            },
            variant: CustomButtonVariant.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildLabelRow(
    String label,
    int value,
    int index,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textLight : AppColors.ink,
          ),
        ),
        _buildField(
          label: '',
          value: value,
          index: index,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDark;

  const _CounterButton({
    required this.icon,
    required this.onPressed,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: IconButton(
        icon: Icon(icon, size: 16, color: AppColors.primary),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }
}
