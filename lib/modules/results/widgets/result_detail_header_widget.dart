import 'dart:async';

import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../models/result_model.dart';
import 'result_detail_header_info_widget.dart';

class ResultDetailHeader extends StatelessWidget {
  final BranchDetail branch;
  final bool isDark;

  const ResultDetailHeader({
    super.key,
    required this.branch,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResultDetailImageSlider(images: branch.hotelImages, isDark: isDark),
        ResultDetailHeaderInfo(branch: branch, isDark: isDark),
      ],
    );
  }
}

class ResultDetailImageSlider extends StatefulWidget {
  final List<ImageItem> images;
  final bool isDark;

  const ResultDetailImageSlider({
    super.key,
    required this.images,
    required this.isDark,
  });

  @override
  State<ResultDetailImageSlider> createState() =>
      _ResultDetailImageSliderState();
}

class _ResultDetailImageSliderState extends State<ResultDetailImageSlider> {
  static const Duration _autoplayDuration = Duration(seconds: 4);
  static const Duration _pageTransition = Duration(milliseconds: 300);

  final PageController _controller = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.images.length > 1) {
      _startAutoplay();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoplay() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoplayDuration, (_) => _tick());
  }

  void _restartAutoplay() {
    if (widget.images.length > 1) {
      _startAutoplay();
    }
  }

  void _tick() {
    if (!_controller.hasClients || widget.images.length <= 1) return;
    final next = _index + 1;
    if (next >= widget.images.length) {
      _controller.animateToPage(
        0,
        duration: _pageTransition,
        curve: Curves.easeInOut,
      );
    } else {
      _controller.nextPage(duration: _pageTransition, curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return SizedBox(
        height: 220,
        width: double.infinity,
        child: _placeholder(),
      );
    }

    return SizedBox(
      height: 220,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              _restartAutoplay();
            },
            itemBuilder: (context, i) {
              final url = widget.images[i].displayUrl;
              if (url.isEmpty) return _placeholder();
              return CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 220,
                placeholder: (context, url) => Container(
                  color: widget.isDark
                      ? AppColors.cardDark
                      : AppColors.cardLight,
                  child: const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => _placeholder(),
              );
            },
          ),
          if (widget.images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: widget.isDark ? AppColors.cardDark : AppColors.cardLight,
      child: const Center(
        child: Icon(Icons.hotel_rounded, size: 56, color: AppColors.muted),
      ),
    );
  }
}
