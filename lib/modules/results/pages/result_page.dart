import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../routes/app_router.dart';

import '../controllers/result_controller.dart';
import '../models/result_model.dart';
import '../widgets/property_card_widget.dart';

class ResultPage extends ConsumerStatefulWidget {
  static const routeName = '/results';

  final ResultSearchParams params;

  const ResultPage({super.key, required this.params});

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  late final ScrollController _scrollController;

  static const _loadMoreThreshold = 200.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - _loadMoreThreshold) {
      final state = ref.read(resultControllerProvider(widget.params));
      final data = state.value;
      final isLoadingMore =
          state.isLoading && data != null && data.results.isNotEmpty;
      if (!isLoadingMore && data != null && data.pagination.hasNext) {
        ref
            .read(resultControllerProvider(widget.params).notifier)
            .loadNextPage();
      }
    }
  }

  String _formatDateRange(ResultSearchParams params) {
    if (params.checkIn.isEmpty || params.checkOut.isEmpty) return '';
    return '${params.checkIn} – ${params.checkOut}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asyncState = ref.watch(resultControllerProvider(widget.params));

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: Icon(
        //     Icons.arrow_back_rounded,
        //     color: isDark ? AppColors.textLight : AppColors.ink,
        //   ),
        //   onPressed: () => context.pop(),
        // ),
        title: const Text(
          'Hasil Pencarian',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, size: 16, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        if (widget.params.location.isNotEmpty)
                          widget.params.location,
                        if (_formatDateRange(widget.params).isNotEmpty)
                          _formatDateRange(widget.params),
                        '${widget.params.adults} Dewasa',
                        if (widget.params.children > 0)
                          '${widget.params.children} Anak',
                      ].join(' • '),
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(asyncState)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AsyncValue<ResultSearchResponse?> asyncState) {
    return asyncState.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (error, stackTrace) => _buildError(context, error),
      data: (data) {
        if (data == null || data.results.isEmpty) {
          return _buildEmpty(context);
        }
        return _buildResultList(context, data);
      },
    );
  }

  Widget _buildResultList(BuildContext context, ResultSearchResponse data) {
    final asyncState = ref.watch(resultControllerProvider(widget.params));
    final isLoadingMore = asyncState.isLoading;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          ref.read(resultControllerProvider(widget.params).notifier).refresh(),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: data.results.length + (data.pagination.hasNext ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index >= data.results.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: isLoadingMore
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            );
          }
          final item = data.results[index];
          final path = AppRoutes.resultDetail.replaceFirst(
            ':id',
            item.id.toString(),
          );
          final detailUrl =
              '$path?check_in=${widget.params.checkIn}&check_out=${widget.params.checkOut}&adults=${widget.params.adults}&children=${widget.params.children}&rooms=${widget.params.rooms}';
          return PropertyCardWidget(
            item: item,
            searchParams: widget.params,
            onTap: () => context.push(detailUrl),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AppColors.muted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada hasil',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: isDark ? AppColors.textLight : AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba ubah lokasi atau tanggal untuk menemukan properti lain.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 64,
              color: AppColors.muted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat hasil pencarian',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textLight : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Coba Lagi',
              variant: CustomButtonVariant.primary,
              onPressed: () => ref
                  .read(resultControllerProvider(widget.params).notifier)
                  .refresh(),
            ),
          ],
        ),
      ),
    );
  }
}
