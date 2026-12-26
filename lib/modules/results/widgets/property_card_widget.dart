import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';

class PropertyCardWidget extends StatelessWidget {
  final ResultItem item;
  final ResultSearchParams searchParams;
  final VoidCallback? onTap;

  const PropertyCardWidget({
    super.key,
    required this.item,
    required this.searchParams,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPrice = item.cheapestPrice != null && item.cheapestPrice! > 0;
    final parsedRating = (double.tryParse(item.avgRating) ?? 0.0)
        .toStringAsFixed(1);

    final bool isAvailable = item.hasAvailability && !item.isFull;
    final String statusLabel = item.isFull
        ? 'Full Booked'
        : (item.hasAvailability ? 'Available' : 'Unavailable');
    final Color statusColor = isAvailable
        ? const Color(0xFF16A34A)
        : (item.isFull ? const Color(0xFFDC2626) : AppColors.muted);

    final imageUrl = item.displayThumb.isNotEmpty
        ? item.displayThumb
        : item.displayImage;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar cached di sebelah kiri
            SizedBox(
              width: 124,
              height: 164,
              child: imageUrl.isEmpty
                  ? _buildImagePlaceholder(isDark)
                  : CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 124,
                      height: 164,
                      fit: BoxFit.cover,
                      memCacheWidth: 400,
                      maxWidthDiskCache: 600,
                      placeholder: (context, url) => _buildImageLoading(isDark),
                      errorWidget: (context, url, error) {
                        debugPrint(
                          'Cached image error [${item.name}]: $url -> $error',
                        );
                        return _buildImagePlaceholder(isDark);
                      },
                    ),
            ),
            // Detail di sebelah kanan
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Nama Branch
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.textLight : AppColors.ink,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // 2. Star rating (bintang hotel)
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < item.starRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 14,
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
                          size: 14,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // 4. avg_rating (badge hijau) / review_count
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16A34A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                parsedRating,
                                style: const TextStyle(
                                  fontSize: 11,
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
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 5. Harga & 6. Status (Available / Full Booked)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: hasPrice
                              ? Text(
                                  formatIdr(item.cheapestPrice!.toDouble()),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.grey.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Harga tidak tersedia',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
        child: Icon(Icons.hotel_rounded, size: 36, color: AppColors.muted),
      ),
    );
  }
}
