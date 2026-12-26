import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';
import 'result_section_widget.dart';

class RoomTypesSection extends StatelessWidget {
  final List<RoomTypeDetail> rooms;
  final SearchParams params;
  final bool isDark;

  const RoomTypesSection({
    super.key,
    required this.rooms,
    required this.params,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ResultSection(
      title: 'Tipe Kamar',
      isDark: isDark,
      children: [
        for (final room in rooms)
          _RoomTypeCard(room: room, searchParams: params),
      ],
    );
  }
}

class _RoomTypeCard extends StatelessWidget {
  final RoomTypeDetail room;
  final SearchParams searchParams;

  const _RoomTypeCard({required this.room, required this.searchParams});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = room.primaryImage;
    final ratePlans = room.ratePlans;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        // borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: image != null && image.displayUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CachedNetworkImage(
                          imageUrl: image.displayUrl,
                          fit: BoxFit.cover,
                          width: 90,
                          height: 90,
                          placeholder: (context, url) => Container(
                            color: isDark
                                ? AppColors.cardDark
                                : AppColors.cardLight,
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: isDark
                                ? AppColors.cardDark
                                : AppColors.cardLight,
                            child: const Center(
                              child: Icon(
                                Icons.hotel_rounded,
                                size: 30,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        color: isDark
                            ? AppColors.cardDark
                            : AppColors.cardLight,
                        child: const Center(
                          child: Icon(
                            Icons.hotel_rounded,
                            size: 30,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            room.name?.isEmpty ?? true
                                ? 'Tipe Kamar'
                                : room.name!,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.white : AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: room.isFull
                                ? AppColors.danger.withValues(alpha: 0.12)
                                : AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            room.isFull
                                ? 'Penuh'
                                : 'Tersedia${room.availableCount != null ? ' (${room.availableCount})' : ''}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: room.isFull
                                  ? AppColors.danger
                                  : AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_rounded,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${room.capacityAdults ?? 0} Dewasa',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (room.capacityChildren != null &&
                            room.capacityChildren! > 0)
                          Row(
                            children: [
                              const Icon(
                                Icons.child_care_rounded,
                                size: 13,
                                color: AppColors.muted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${room.capacityChildren} Anak',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    if (room.description != null &&
                        room.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          room.description!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (ratePlans.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rate Plan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Harga',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...ratePlans.map((rp) => _RatePlanRow(ratePlan: rp)),
          ],
        ],
      ),
    );
  }
}

class _RatePlanRow extends StatelessWidget {
  final RatePlanDetail ratePlan;

  const _RatePlanRow({required this.ratePlan});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final price = formatIdr((ratePlan.basePrice ?? 0).toDouble());
    final policy = ratePlan.cancellationPolicy;
    final hasPolicy =
        policy != null && policy.name != null && policy.name!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ratePlan.name ?? '-',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.white : AppColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (ratePlan.mealPlan != null &&
                        ratePlan.mealPlan!.isNotEmpty)
                      Text(
                        ratePlan.mealPlan!.toUpperCase(),
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                  ],
                ),
              ),
              Text(
                price,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (hasPolicy) ...[
            const SizedBox(height: 8),
            _CancellationBadge(policy: policy),
          ],
        ],
      ),
    );
  }
}

class _CancellationBadge extends StatelessWidget {
  final CancellationPolicy policy;

  const _CancellationBadge({required this.policy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.reply_rounded, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            policy.name!,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
