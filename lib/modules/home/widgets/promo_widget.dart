import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/home_controller.dart';
import '../models/home_model.dart';

class PromoWidget extends ConsumerWidget {
  const PromoWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asyncValue = ref.watch(homePromotionsControllerProvider);

    return asyncValue.when(
      data: (data) {
        if (data == null || data.promotions.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildSection(data.promotions, isDark);
      },
      loading: () => _buildShimmer(isDark),
      error: (e, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildSection(List<PromotionItem> promos, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              Icon(
                MingCuteIcons.mgc_fire_line,
                size: 22,
                color: Colors.orangeAccent,
              ),
              const SizedBox(width: 8),
              Text(
                'Promo Terbaru',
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
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: promos.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                right: index == promos.length - 1 ? 4 : 12,
              ),
              child: SizedBox(
                width: 300,
                child: _buildTicket(promos[index], isDark),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTicket(PromotionItem promo, bool isDark) {
    return Stack(
      children: [
        ClipPath(
          clipper: const TicketClipper(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: AppColors.primaryGradient),
            child: const _TicketDivider(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          promo.discountLabel,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          promo.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          promo.description,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFEEEEEE),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        if (promo.minBookingLabel.isNotEmpty)
                          Text(
                            promo.minBookingLabel,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE7EEF9),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'KODE PROMO',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD7E3F8),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 1,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Text(
                            promo.code,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 10,
                              color: Color(0xFFD7E3F8),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Berlaku s.d. ${promo.validUntilLabel}',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFD7E3F8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: 3,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(right: index == 2 ? 4 : 12),
              child: SizedBox(
                width: 300,
                child: ClipPath(
                  clipper: const TicketClipper(),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: isDark ? AppColors.cardDark : AppColors.cardLight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 24,
                          margin: const EdgeInsets.only(left: 14, bottom: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.cardDark
                                : AppColors.cardLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Container(
                          width: 120,
                          height: 16,
                          margin: const EdgeInsets.only(left: 14, bottom: 8),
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
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TicketClipper extends CustomClipper<Path> {
  const TicketClipper();

  @override
  Path getClip(Size size) {
    const corner = 14.0;
    const notchR = 10.0;
    final midX = size.width / 2;

    final path = Path();

    path.moveTo(0, corner);
    path.quadraticBezierTo(0, 0, corner, 0);

    path.lineTo(midX - notchR, 0);
    path.arcToPoint(
      Offset(midX + notchR, 0),
      radius: const Radius.circular(notchR),
      clockwise: false,
    );

    path.lineTo(size.width - corner, 0);
    path.quadraticBezierTo(size.width, 0, size.width, corner);

    path.lineTo(size.width, size.height - corner);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - corner,
      size.height,
    );

    path.lineTo(midX + notchR, size.height);
    path.arcToPoint(
      Offset(midX - notchR, size.height),
      radius: const Radius.circular(notchR),
      clockwise: false,
    );

    path.lineTo(corner, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - corner);

    path.lineTo(0, corner);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant TicketClipper oldClipper) => false;
}

class _TicketDivider extends StatelessWidget {
  const _TicketDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _DashedVerticalLinePainter(
            color: Colors.white.withValues(alpha: 0.25),
            ticketWidth: constraints.maxWidth,
          ),
        );
      },
    );
  }
}

class _DashedVerticalLinePainter extends CustomPainter {
  final Color color;
  final double ticketWidth;

  const _DashedVerticalLinePainter({
    required this.color,
    required this.ticketWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final cx = ticketWidth / 2;
    double y = 5;
    while (y < size.height - 5) {
      final double endY = (y + 6).clamp(0.0, size.height - 5).toDouble();

      canvas.drawLine(Offset(cx, y), Offset(cx, endY), paint);

      y += 10;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedVerticalLinePainter old) =>
      old.color != color || old.ticketWidth != ticketWidth;
}
