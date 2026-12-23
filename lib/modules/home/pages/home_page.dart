import 'package:flutter/services.dart';

import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../notification/pages/notification_page.dart';
import '../widgets/header_widget.dart';
import '../widgets/form_widget.dart';
import '../widgets/promo_widget.dart';
import '../widgets/latest_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        body: _HomeScrollContent(topInset: topInset, isDark: isDark),
      ),
    );
  }
}

class _HomeScrollContent extends StatefulWidget {
  final double topInset;
  final bool isDark;

  const _HomeScrollContent({required this.topInset, required this.isDark});

  @override
  State<_HomeScrollContent> createState() => _HomeScrollContentState();
}

class _HomeScrollContentState extends State<_HomeScrollContent> {
  double _scrollOffset = 0.0;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Color.lerp(
      Colors.transparent,
      AppColors.primary,
      _scrollOffset / 60.0,
    )!;

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (!mounted) return false;
            setState(() {
              _scrollOffset = notification.metrics.pixels.clamp(0.0, 60.0);
            });
            return false;
          },
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: widget.topInset + 240,
                  child: _buildBackground(),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    widget.topInset + 96,
                    20,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: widget.isDark
                              ? AppColors.cardDark
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: widget.isDark ? 0.35 : 0.10,
                              ),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const FormWidget(),
                      ),
                      const SizedBox(height: 24),
                      const PromoWidget(),
                      const SizedBox(height: 24),
                      const LatestWidget(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            color: bgColor,
            padding: EdgeInsets.only(
              top: widget.topInset + 12,
              left: 20,
              right: 20,
              bottom: 12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getGreeting(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: AppColors.white,
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      MingCuteIcons.mgc_notification_line,
                      size: 22,
                      color: AppColors.white,
                    ),
                    onPressed: () => context.push(NotificationPage.routeName),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color.lerp(AppColors.primary, Colors.black, 0.3)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        children: [
          Positioned(top: -50, right: -40, child: _buildCircle(180)),
          Positioned(bottom: -60, left: -30, child: _buildCircle(150)),
        ],
      ),
    );
  }

  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }
}
