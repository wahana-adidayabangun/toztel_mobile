import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../models/result_model.dart';

class FixedPriceBar extends StatelessWidget {
  final ResultDetailResponse detail;
  final bool isDark;
  final VoidCallback onTapPilihKamar;

  const FixedPriceBar({
    super.key,
    required this.detail,
    required this.isDark,
    required this.onTapPilihKamar,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Harga terendah',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatIdr(detail.cheapestPrice.toDouble()),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.white : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CustomButton(
              text: 'Pilih Kamar',
              variant: CustomButtonVariant.primary,
              isExpanded: false,
              height: 40,
              onPressed: onTapPilihKamar,
            ),
          ],
        ),
      ),
    );
  }
}
