import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';

class ResultDetailHeaderInfo extends StatelessWidget {
  final BranchDetail branch;
  final bool isDark;

  const ResultDetailHeaderInfo({
    super.key,
    required this.branch,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.white : AppColors.ink;
    final mutedColor = isDark ? AppColors.white : AppColors.muted;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${branch.starRating ?? 0} Bintang',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // if (branch.pmsMode != null && branch.pmsMode!.isNotEmpty)
              //   Container(
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 8,
              //       vertical: 4,
              //     ),
              //     decoration: BoxDecoration(
              //       color: isDark ? AppColors.cardDark : AppColors.surface,
              //       borderRadius: BorderRadius.circular(6),
              //       border: Border.all(color: AppColors.divider),
              //     ),
              //     child: Text(
              //       branch.pmsMode!.toUpperCase(),
              //       style: TextStyle(
              //         fontSize: 10,
              //         fontWeight: FontWeight.w600,
              //         color: textColor,
              //       ),
              //     ),
              //   ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            branch.name.isEmpty ? 'Properti' : branch.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_rounded, size: 14, color: mutedColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  branch.address?.isEmpty ?? true ? '-' : branch.address!,
                  style: TextStyle(fontSize: 12, color: mutedColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
