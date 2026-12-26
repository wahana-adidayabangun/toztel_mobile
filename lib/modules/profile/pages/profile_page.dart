import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../routes/app_router.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../models/profile_model.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profileAsync = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      body: SafeArea(
        bottom: false,
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: isDark ? AppColors.muted : Colors.grey[400],
                ),
                const SizedBox(height: 12),
                Text(
                  'Gagal memuat profil',
                  style: TextStyle(
                    color: isDark ? AppColors.muted : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          data: (profile) => _buildContent(context, ref, isDark, profile),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    bool isDark,
    ProfileModel? profile,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _buildHeader(context, isDark, profile),
        const SizedBox(height: 16),
        if (profile != null && profile.isTempoMember) ...[
          _buildTempoCard(context, ref, isDark),
          const SizedBox(height: 16),
        ],
        _buildSectionTitle('Akun', isDark),
        _buildMenuGroup(context, isDark, [
          _MenuItem(
            icon: Icons.receipt_long_rounded,
            label: 'Pesanan Saya',
            onTap: () => context.push(AppRoutes.myBookings),
          ),
          _MenuItem(
            icon: Icons.lock_outline_rounded,
            label: 'Keamanan',
            onTap: () => context.push(AppRoutes.security),
          ),
          _MenuItem(
            icon: Icons.password_rounded,
            label: 'Ubah Kata Sandi',
            onTap: () => context.push(AppRoutes.updatePassword),
          ),
          _MenuItem(
            icon: Icons.settings_outlined,
            label: 'Pengaturan Aplikasi',
            onTap: () => context.push(AppRoutes.settings),
          ),
        ]),
        const SizedBox(height: 16),
        _buildSectionTitle('Informasi & Bantuan', isDark),
        _buildMenuGroup(context, isDark, [
          _MenuItem(
            icon: Icons.info_outline_rounded,
            label: 'Info Aplikasi',
            onTap: () => context.push(AppRoutes.appInfo),
          ),
          _MenuItem(
            icon: Icons.privacy_tip_outlined,
            label: 'Kebijakan Privasi',
            onTap: () => context.push(AppRoutes.privacy),
          ),
          _MenuItem(
            icon: Icons.description_outlined,
            label: 'Syarat & Ketentuan',
            onTap: () => context.push(AppRoutes.term),
          ),
          _MenuItem(
            icon: Icons.help_outline_rounded,
            label: 'Pusat Bantuan',
            onTap: () => context.push(AppRoutes.categoryHelp),
          ),
        ]),
        const SizedBox(height: 24),
        _buildLogoutButton(context, ref, isDark),
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    ProfileModel? profile,
  ) {
    final name = profile?.name.isNotEmpty == true ? profile!.name : 'Pengguna';

    final isVerified = profile?.isVerified == 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color.lerp(AppColors.primary, Colors.black, 0.25)!,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 38,
              backgroundColor: Colors.white,
              backgroundImage: profile?.avatar != null
                  ? NetworkImage(profile!.avatar!)
                  : null,
              child: profile?.avatar == null
                  ? Text(
                      _initials(name),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
          ),

          const SizedBox(width: 16),

          // Profile Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  profile?.email ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),

                if (profile?.phone != null && profile!.phone!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    profile.phone!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Status Badges
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildBadge(
                      icon: isVerified
                          ? Icons.verified_rounded
                          : Icons.warning_rounded,
                      label: isVerified ? 'Terverifikasi' : 'Belum Verifikasi',
                      color: isVerified ? AppColors.success : AppColors.warning,
                    ),

                    if (profile?.memberType != null)
                      _buildBadge(
                        icon: Icons.workspace_premium_rounded,
                        label: profile!.isTempoMember
                            ? 'Member Tempo'
                            : 'Member Biasa',
                        color: profile.isTempoMember
                            ? AppColors.warning
                            : AppColors.primary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTempoCard(BuildContext context, WidgetRef ref, bool isDark) {
    final radius = BorderRadius.circular(18);

    return Material(
      color: isDark ? AppColors.cardDark : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        onTap: () => context.push(AppRoutes.bills),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.request_quote_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tagihan Tempo',
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lihat & bayar tagihan tempo Anda',
                      style: TextStyle(
                        color: isDark ? AppColors.muted : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? AppColors.muted : Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.muted : Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildMenuGroup(
    BuildContext context,
    bool isDark,
    List<_MenuItem> items,
  ) {
    return Material(
      color: isDark ? AppColors.cardDark : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              ListTile(
                onTap: item.onTap,
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, size: 20, color: AppColors.primary),
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                    if (item.badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppColors.muted : Colors.grey[400],
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 68,
                  color: isDark
                      ? AppColors.muted.withValues(alpha: 0.15)
                      : AppColors.divider,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref, bool isDark) {
    return CustomButton(
      text: 'Keluar',
      variant: CustomButtonVariant.outline,
      foregroundColor: AppColors.danger,
      prefixIcon: Icons.logout_rounded,
      height: 52,
      borderRadius: 14,
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Keluar'),
            content: const Text('Apakah Anda yakin ingin keluar dari akun?'),
            actions: [
              CustomButton(
                text: 'Batal',
                variant: CustomButtonVariant.ghost,
                isExpanded: false,
                onPressed: () => Navigator.pop(context, false),
              ),
              CustomButton(
                text: 'Keluar',
                variant: CustomButtonVariant.primary,
                backgroundColor: AppColors.danger,
                isExpanded: false,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        );

        if (confirmed == true) {
          await ref.read(authControllerProvider.notifier).logout();
          if (context.mounted) {
            context.go(AppRoutes.login);
          }
        }
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String? badge;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.badge,
    required this.onTap,
  });
}
