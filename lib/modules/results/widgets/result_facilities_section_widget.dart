import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';
import 'result_section_widget.dart';

class FacilitiesSection extends StatelessWidget {
  final List<FacilityItem> facilities;
  final bool isDark;

  const FacilitiesSection({
    super.key,
    required this.facilities,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ResultSection(
      title: 'Fasilitas Properti',
      isDark: isDark,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: facilities
                .take(8)
                .map((f) => _FacilityChip(facility: f))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _FacilityChip extends StatelessWidget {
  final FacilityItem facility;

  const _FacilityChip({required this.facility});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _parseFacilityIcon(facility.icon),
            size: 14,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            facility.name ?? '-',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _parseFacilityIcon(String? iconName) {
  if (iconName == null || iconName.isEmpty) return Icons.info_rounded;
  final name = iconName.toLowerCase();
  return switch (name) {
    'mdi:pool' => Icons.pool_rounded,
    'mdi:spa' => Icons.spa_rounded,
    'mdi:store' => Icons.store_rounded,
    'mdi:atm' => Icons.atm_rounded,
    'mdi:air-conditioner' => Icons.ac_unit_rounded,
    'mdi:shower' => Icons.shower_rounded,
    'mdi:television' => Icons.tv_rounded,
    'mdi:wifi' => Icons.wifi_rounded,
    'mdi:glass-cocktail' => Icons.local_bar_rounded,
    'mdi:safe' => Icons.security_rounded,
    _ => Icons.info_rounded,
  };
}
