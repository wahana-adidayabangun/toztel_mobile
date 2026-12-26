import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../routes/app_router.dart';

import '../controllers/result_controller.dart';
import '../models/result_model.dart';
import '../widgets/result_about_section_widget.dart';
import '../widgets/result_detail_header_widget.dart';
import '../widgets/result_detail_info_bar_widget.dart';
import '../widgets/result_facilities_section_widget.dart';
import '../widgets/result_price_section_widget.dart';
import '../widgets/result_room_types_section_widget.dart';

class ResultDetailPage extends ConsumerStatefulWidget {
  static const routeName = '/search/:id';

  final int branchId;
  final ResultSearchParams searchParams;

  const ResultDetailPage({
    super.key,
    required this.branchId,
    required this.searchParams,
  });

  @override
  ConsumerState<ResultDetailPage> createState() => _ResultDetailPageState();
}

class _ResultDetailPageState extends ConsumerState<ResultDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scrollViewKey = GlobalKey();
  final GlobalKey _roomTypesKey = GlobalKey();

  bool _showPriceBar = true;

  ResultDetailKey get _detailKey =>
      (branchId: widget.branchId, params: widget.searchParams);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final roomsContext = _roomTypesKey.currentContext;
    if (roomsContext == null) return;
    final roomsBox = roomsContext.findRenderObject();
    if (roomsBox is! RenderBox || !roomsBox.hasSize) return;

    final viewportContext = _scrollViewKey.currentContext;
    if (viewportContext == null) return;
    final viewportBox = viewportContext.findRenderObject();
    if (viewportBox is! RenderBox || !viewportBox.hasSize) return;

    final roomsTop = roomsBox.localToGlobal(Offset.zero).dy;
    final viewportTop = viewportBox.localToGlobal(Offset.zero).dy;

    final show = roomsTop > viewportTop + viewportBox.size.height;
    if (show != _showPriceBar) {
      setState(() => _showPriceBar = show);
    }
  }

  void _scrollToRoomTypes() {
    final context = _roomTypesKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asyncState = ref.watch(resultDetailControllerProvider(_detailKey));

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Detail Properti',
          style: TextStyle(color: AppColors.white),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Perbarui',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: asyncState.isLoading
                ? null
                : () => ref
                      .read(resultDetailControllerProvider(_detailKey).notifier)
                      .refresh(),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: asyncState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => _buildError(context, error),
          data: (detail) {
            if (detail == null) {
              return _buildEmpty(context);
            }
            return _buildBody(context, detail, isDark);
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ResultDetailResponse detail,
    bool isDark,
  ) {
    final branch = detail.branch;
    final List<RoomTypeDetail> displayRooms =
        detail.filteredRoomTypes.isNotEmpty
        ? detail.filteredRoomTypes
        : branch.roomTypes;

    return Stack(
      children: [
        SingleChildScrollView(
          key: _scrollViewKey,
          controller: _scrollController,
          padding: EdgeInsets.only(bottom: _showPriceBar ? 90 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResultDetailHeader(branch: branch, isDark: isDark),
              const SizedBox(height: 16),
              ResultDetailInfoBar(
                branch: branch,
                cheapestPrice: detail.cheapestPrice,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              if (branch.description != null && branch.description!.isNotEmpty)
                AboutSection(description: branch.description!, isDark: isDark),
              const SizedBox(height: 16),
              if (branch.facilities.isNotEmpty)
                FacilitiesSection(
                  facilities: branch.facilities,
                  isDark: isDark,
                ),
              const SizedBox(height: 16),
              if (displayRooms.isNotEmpty)
                RoomTypesSection(
                  key: _roomTypesKey,
                  rooms: displayRooms,
                  params: detail.params,
                  isDark: isDark,
                ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: CustomButton(
                  text: 'Pilih Kamar & Pesan',
                  variant: CustomButtonVariant.primary,
                  isExpanded: true,
                  onPressed: () {
                    context.push(
                      AppRoutes.booking,
                      extra: {'branch_id': branch.id, 'params': detail.params},
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (_showPriceBar)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FixedPriceBar(
              detail: detail,
              isDark: isDark,
              onTapPilihKamar: _scrollToRoomTypes,
            ),
          ),
      ],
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
              'Gagal memuat detail properti',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.white : AppColors.ink,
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
                  .read(resultDetailControllerProvider(_detailKey).notifier)
                  .refresh(),
            ),
          ],
        ),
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
            Icons.hotel_outlined,
            size: 64,
            color: AppColors.muted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Detail tidak tersedia',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.white : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
