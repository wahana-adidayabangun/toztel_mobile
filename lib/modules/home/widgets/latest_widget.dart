import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/home_controller.dart';
import '../models/home_model.dart';

class LatestWidget extends ConsumerWidget {
  const LatestWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asyncValue = ref.watch(homeLatestBranchesControllerProvider);

    return asyncValue.when(
      data: (data) {
        if (data == null || data.branches.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildHorizontalList(data.branches, isDark);
      },
      loading: () => _buildShimmer(isDark),
      error: (e, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildHorizontalList(List<LatestBranchItem> branches, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              Icon(
                MingCuteIcons.mgc_star_2_fill,
                size: 22,
                color: Colors.orangeAccent,
              ),
              const SizedBox(width: 8),
              Text(
                'Populer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textLight : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: branches.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                right: index == branches.length - 1 ? 4 : 12,
              ),
              child: SizedBox(
                width: 260,
                child: _buildCard(branches[index], isDark),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(LatestBranchItem item, bool isDark) {
    final parsedRating = (double.tryParse(item.avgRating) ?? 0.0)
        .toStringAsFixed(1);
    final imageUrl = item.displayImage;
    final hasPrice = item.cheapestPrice != null && item.cheapestPrice! > 0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top image
          SizedBox(
            width: double.infinity,
            height: 160,
            child: imageUrl.isEmpty
                ? _buildImagePlaceholder(isDark)
                : CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: double.infinity,
                    height: 160,
                    fit: BoxFit.cover,
                    memCacheWidth: 800,
                    maxWidthDiskCache: 1200,
                    placeholder: (context, url) => _buildImageLoading(isDark),
                    errorWidget: (context, url, error) {
                      debugPrint(
                        'Cached image error [${item.name}]: $url -> $error',
                      );
                      return _buildImagePlaceholder(isDark);
                    },
                  ),
          ),
          // Detail di bawah
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Nama Branch
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textLight : AppColors.ink,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // 2. Star rating
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < item.starRating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 13,
                      color: Colors.amber,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // 3. Address
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 13,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.address,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // 4. Rating badge & review_count
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            parsedRating,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '(${item.reviewCount} ulasan)',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // 5. Harga
                // Row(
                //   children: [
                //     if (hasPrice)
                //       Text(
                //         formatIdr(item.cheapestPrice!.toDouble()),
                //         style: TextStyle(
                //           fontSize: 14,
                //           fontWeight: FontWeight.w800,
                //           color: AppColors.primary,
                //         ),
                //         maxLines: 1,
                //         overflow: TextOverflow.ellipsis,
                //       )
                //     else
                //       Container(
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 7,
                //           vertical: 2,
                //         ),
                //         decoration: BoxDecoration(
                //           color: AppColors.grey.withValues(alpha: 0.15),
                //           borderRadius: BorderRadius.circular(5),
                //         ),
                //         child: const Text(
                //           'Harga tidak tersedia',
                //           style: TextStyle(
                //             fontSize: 9,
                //             fontWeight: FontWeight.w700,
                //             color: AppColors.grey,
                //           ),
                //           maxLines: 1,
                //           overflow: TextOverflow.ellipsis,
                //         ),
                //       ),
                //   ],
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageLoading(bool isDark) {
    return Container(
      color: isDark ? AppColors.cardDark : AppColors.cardLight,
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(bool isDark) {
    return Container(
      color: isDark ? AppColors.cardDark : AppColors.cardLight,
      child: const Center(
        child: Icon(Icons.hotel_rounded, size: 32, color: AppColors.muted),
      ),
    );
  }

  Widget _buildShimmer(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            width: 80,
            height: 20,
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.cardLight,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: 3,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(right: index == 2 ? 4 : 12),
              child: SizedBox(
                width: 260,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.cardDark
                              : AppColors.cardLight,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              height: 14,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardDark
                                    : AppColors.cardLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 80,
                              height: 11,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardDark
                                    : AppColors.cardLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 60,
                              height: 11,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardDark
                                    : AppColors.cardLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 70,
                              height: 18,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardDark
                                    : AppColors.cardLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
