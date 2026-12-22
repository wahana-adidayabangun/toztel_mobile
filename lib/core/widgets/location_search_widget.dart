import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';

class LocationSearchWidget extends ConsumerStatefulWidget {
  final String? initialLocation;
  final void Function(String location)? onLocationSelected;

  const LocationSearchWidget({
    super.key,
    this.initialLocation,
    this.onLocationSelected,
  });

  @override
  ConsumerState<LocationSearchWidget> createState() => _LocationSearchWidgetState();
}

class _LocationSearchWidgetState extends ConsumerState<LocationSearchWidget> {
  final _searchController = TextEditingController();
  final List<String> _recentLocations = [
    'Jakarta',
    'Bali',
    'Yogyakarta',
    'Bandung',
    'Surabaya',
  ];
  final List<String> _popularDestinations = [
    'Jakarta',
    'Bali',
    'Yogyakarta',
    'Bandung',
    'Surabaya',
    'Lombok',
    'Medan',
    'Makassar',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      _searchController.text = widget.initialLocation!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectLocation(String location) {
    widget.onLocationSelected?.call(location);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 1),
            ),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? AppColors.textLight : AppColors.ink,
              ),
              decoration: InputDecoration(
                hintText: 'Kota, hotel, atau area...',
                hintStyle: TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.muted,
                  size: 20,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () => _searchController.clear(),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.muted,
                          ),
                        ),
                      )
                    : null,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (_searchController.text.isEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Terbaru',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textLight : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._recentLocations.map((loc) => _LocationTile(
                        title: loc,
                        subtitle: 'Lokasi terbaru',
                        icon: Icons.access_time_rounded,
                        onTap: () => _selectLocation(loc),
                      )),
                      const SizedBox(height: 24),
                      Text(
                        'Tujuan Populer',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textLight : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._popularDestinations.map((loc) => _LocationTile(
                        title: loc,
                        subtitle: 'Destinasi populer',
                        icon: Icons.location_on_rounded,
                        onTap: () => _selectLocation(loc),
                      )),
                    ],
                  ),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Hasil pencarian',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textLight : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._popularDestinations
                          .where((loc) =>
                              loc.toLowerCase().contains(
                                _searchController.text.toLowerCase(),
                              ))
                          .map((loc) => _LocationTile(
                            title: loc,
                            subtitle: 'Destinasi populer',
                            icon: Icons.location_on_rounded,
                            onTap: () => _selectLocation(loc),
                          ))
                          .toList(),
                      if (_popularDestinations
                          .where((loc) =>
                              loc.toLowerCase().contains(
                                _searchController.text.toLowerCase(),
                              ))
                          .isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Tidak ada hasil ditemukan',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _LocationTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.divider,
            width: 0.5,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        visualDensity: VisualDensity(horizontal: -4, vertical: -2),
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textLight : AppColors.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.muted,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          size: 16,
          color: AppColors.muted,
        ),
        onTap: onTap,
      ),
    );
  }
}
