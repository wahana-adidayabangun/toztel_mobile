import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';

class ResultDetailInfoBar extends StatelessWidget {
  final BranchDetail branch;
  final int cheapestPrice;
  final bool isDark;

  const ResultDetailInfoBar({
    super.key,
    required this.branch,
    required this.cheapestPrice,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        // borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: _InfoItem(
              icon: Icons.star_rounded,
              label: 'Rating',
              value: (double.tryParse(branch.avgRating ?? '0') ?? 0)
                  .toStringAsFixed(1),
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: _InfoItem(
              icon: Icons.reviews_rounded,
              label: 'Ulasan',
              value: '${branch.reviewCount} ulasan',
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: _InfoItem(
              icon: Icons.check_circle_rounded,
              label: 'Tersedia',
              value: cheapestPrice > 0 ? 'Tersedia' : 'Tidak tersedia',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.white : AppColors.ink,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
