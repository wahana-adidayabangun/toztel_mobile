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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCard(
              label: 'Kamar',
              description: 'Jumlah kamar',
              icon: Icons.bed_rounded,
              value: _rooms,
              min: 1,
              index: 0,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildCard(
              label: 'Dewasa',
              description: 'Tamu dewasa',
              icon: Icons.person_rounded,
              value: _adults,
              min: 1,
              index: 1,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildCard(
              label: 'Anak-Anak',
              description: 'Tamu anak',
              icon: Icons.child_care_rounded,
              value: _children,
              min: 0,
              index: 2,
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: CustomButton(
                text: 'Selesai',
                onPressed: () {
                  widget.onChanged?.call(_rooms, _adults, _children);
                },
                variant: CustomButtonVariant.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String label,
    required String description,
    required IconData icon,
    required int value,
    required int min,
    required int index,
    required bool isDark,
  }) {
    final textColor = isDark ? AppColors.textLight : AppColors.ink;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.fieldDark : AppColors.fieldLight,
        borderRadius: BorderRadius.circular(18),
      ),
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
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          _CounterButton(
            icon: Icons.remove_rounded,
            onPressed: () => _decrement(index),
            isActive: value > min,
            filled: false,
          ),
          SizedBox(
            width: 40,
            child: Text(
              value.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Inter',
                color: textColor,
              ),
            ),
          ),
          _CounterButton(
            icon: Icons.add_rounded,
            onPressed: () => _increment(index),
            isActive: true,
            filled: true,
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isActive;
  final bool filled;

  const _CounterButton({
    required this.icon,
    required this.onPressed,
    required this.isActive,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.muted;

    return Material(
      color: filled ? AppColors.primary : Colors.transparent,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : BorderSide(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: filled ? Colors.white : color),
        ),
      ),
    );
  }
}
