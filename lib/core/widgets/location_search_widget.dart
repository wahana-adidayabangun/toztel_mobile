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
  ConsumerState<LocationSearchWidget> createState() =>
      _LocationSearchWidgetState();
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
    final fieldColor = isDark ? AppColors.dark : AppColors.background;
    final textColor = isDark ? AppColors.textLight : AppColors.ink;
    final query = _searchController.text.toLowerCase();
    final results = _popularDestinations
        .where((loc) => loc.toLowerCase().contains(query))
        .toList();

    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              decoration: InputDecoration(
                hintText: 'Kota, hotel, atau area...',
                hintStyle: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () => _searchController.clear(),
                        child: const Icon(
                          Icons.cancel_rounded,
                          size: 20,
                          color: AppColors.muted,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: fieldColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: _inputBorder(Colors.transparent),
                enabledBorder: _inputBorder(Colors.transparent),
                focusedBorder: _inputBorder(AppColors.primary),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              children: [
                if (_searchController.text.isEmpty) ...[
                  _buildSectionTitle('Terbaru', textColor),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentLocations
                        .map((loc) => _buildChip(loc, fieldColor, textColor))
                        .toList(),
                  ),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Tujuan Populer', textColor),
                  ..._popularDestinations.map(_buildDestinationTile),
                ] else ...[
                  _buildSectionTitle('Hasil pencarian', textColor),
                  ...results.map(_buildDestinationTile),
                  if (results.isEmpty) _buildEmptyState(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _inputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _buildChip(String location, Color background, Color textColor) {
    return ActionChip(
      onPressed: () => _selectLocation(location),
      avatar: const Icon(
        Icons.history_rounded,
        size: 16,
        color: AppColors.primary,
      ),
      label: Text(location),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      backgroundColor: background,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    );
  }

  Widget _buildDestinationTile(String location) {
    return _LocationTile(
      title: location,
      subtitle: 'Destinasi populer',
      icon: Icons.location_on_rounded,
      onTap: () => _selectLocation(location),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: AppColors.muted),
            SizedBox(height: 12),
            Text(
              'Tidak ada hasil ditemukan',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        ),
      ),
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textLight : AppColors.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        trailing: const Icon(
          Icons.north_east_rounded,
          size: 18,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
