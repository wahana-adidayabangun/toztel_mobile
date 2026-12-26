import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../controllers/my_booking_controller.dart';
import '../models/my_booking_model.dart';
import '../widgets/my_booking_card_widget.dart';
import 'my_booking_detail_page.dart';

class MyBookingPage extends ConsumerStatefulWidget {
  static const routeName = '/my-bookings';

  const MyBookingPage({super.key});

  @override
  ConsumerState<MyBookingPage> createState() => _MyBookingPageState();
}

class _MyBookingPageState extends ConsumerState<MyBookingPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 240) {
      return;
    }

    final state = ref.read(myBookingControllerProvider);
    final data = state.value;
    if (data != null && data.pagination.hasNext && !state.isLoading) {
      ref.read(myBookingControllerProvider.notifier).loadNextPage();
    }
  }

  void _openDetail(BuildContext context, MyBooking booking) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MyBookingDetailPage(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asyncState = ref.watch(myBookingControllerProvider);
    final data = asyncState.value;
    final hasData = data != null && data.data.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Perbarui',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: asyncState.isLoading
                ? null
                : () =>
                      ref.read(myBookingControllerProvider.notifier).refresh(),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: _buildBody(asyncState, data, hasData),
      ),
    );
  }

  Widget _buildBody(
    AsyncValue<MyBookingResponse?> asyncState,
    MyBookingResponse? data,
    bool hasData,
  ) {
    if (asyncState.isLoading && data == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (asyncState.hasError && data == null) {
      return _buildError(context, asyncState.error ?? 'Unknown error');
    }

    if (data == null || data.data.isEmpty) {
      return _buildEmpty();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(myBookingControllerProvider.notifier).refresh(),
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: data.data.length + (data.pagination.hasNext ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= data.data.length) {
            return _buildLoadMore(asyncState);
          }
          return MyBookingCardWidget(
            booking: data.data[index],
            onTap: () => _openDetail(context, data.data[index]),
          );
        },
      ),
    );
  }

  Widget _buildLoadMore(AsyncValue<MyBookingResponse?> asyncState) {
    if (asyncState.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    return const SizedBox(height: 12);
  }

  Widget _buildEmpty() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: AppColors.muted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada pemesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pemesanan hotel atau villa yang kamu buat akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ),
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
              'Gagal memuat pemesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage(error),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Coba Lagi',
              variant: CustomButtonVariant.primary,
              onPressed: () =>
                  ref.read(myBookingControllerProvider.notifier).refresh(),
            ),
          ],
        ),
      ),
    );
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final response = error.response?.data;
      if (response is Map<String, dynamic>) {
        final message = response['message'];
        if (message is String && message.isNotEmpty) return message;
      }

      switch (error.type) {
        case DioExceptionType.connectionError:
          return 'Tidak ada koneksi internet. Periksa jaringan kamu.';
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Waktu permintaan habis. Coba lagi.';
        default:
          break;
      }
    }

    return 'Coba lagi setelah jaringan kembali stabil.';
  }
}
