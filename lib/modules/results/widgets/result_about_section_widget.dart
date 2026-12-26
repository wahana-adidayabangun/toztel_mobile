import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import 'result_section_widget.dart';

class AboutSection extends StatelessWidget {
  final String description;
  final bool isDark;

  const AboutSection({
    super.key,
    required this.description,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ResultSection(
      title: 'Tentang Properti',
      isDark: isDark,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            description,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: isDark ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
        // Text(
        //   description,
        //   style: TextStyle(
        //     fontSize: 13,
        //     height: 1.5,
        //     color: isDark ? AppColors.white : AppColors.ink,
        //   ),
        // ),
      ],
    );
  }
}
