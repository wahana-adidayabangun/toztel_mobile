import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';

class ResultSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;

  const ResultSection({
    super.key,
    required this.title,
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}
