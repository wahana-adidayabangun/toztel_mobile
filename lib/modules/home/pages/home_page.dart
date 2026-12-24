import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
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
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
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
                padding: EdgeInsets.fromLTRB(20, widget.topInset + 96, 20, 24),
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
        // Header overlay di atas (fixed top)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: HeaderWidget(scrollController: _scrollController),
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
