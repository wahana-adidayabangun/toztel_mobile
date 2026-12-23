import 'dart:async';

import '../../../core/exports/core.dart';
import '../../../core/services/public_service.dart';
import '../models/result_model.dart';

// ==========================================================
// PROVIDER — menerima parameter pencarian dari halaman form.
// Family provider dipakai agar setiap kombinasi parameter
// pencarian punya state tersendiri (cache per query).
// ==========================================================
final resultControllerProvider =
    AsyncNotifierProvider.family<
      ResultController,
      ResultSearchResponse?,
      ResultSearchParams
    >(ResultController.new);

class ResultController extends AsyncNotifier<ResultSearchResponse?> {
  ResultController(this.arg);

  final ResultSearchParams arg;

  CancelToken? _searchCancelToken;

  @override
  FutureOr<ResultSearchResponse?> build() async {
    ref.keepAlive();

    ref.onDispose(() {
      _searchCancelToken?.cancel('Provider disposed');
      _searchCancelToken = null;
    });

    return _fetchSearch(arg, page: 1);
  }

  Future<ResultSearchResponse> _fetchSearch(
    ResultSearchParams params, {
    int page = 1,
  }) async {
    _searchCancelToken?.cancel('New search requested');
    final token = CancelToken();
    _searchCancelToken = token;

    final dio = ref.read(publicProvider);

    final data = {...params.toJson(), 'page': page};

    final response = await dio.get('/search', data: data, cancelToken: token);

    final responseData =
        response.data as Map<String, dynamic>? ?? <String, dynamic>{};

    return ResultSearchResponse.fromJson(responseData);
  }

  /// Muat halaman berikutnya (load more) dan gabungkan hasilnya
  /// ke list yang sudah ada.
  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null) return;
    if (!current.pagination.hasNext) return;

    state = const AsyncLoading<ResultSearchResponse?>().copyWithPrevious(state);

    try {
      final next = await _fetchSearch(
        arg,
        page: current.pagination.currentPage + 1,
      );
      final merged = ResultSearchResponse(
        results: [...current.results, ...next.results],
        pagination: next.pagination,
        params: current.params,
      );
      state = AsyncData(merged);
    } catch (e, stackTrace) {
      state = AsyncError<ResultSearchResponse?>(
        e,
        stackTrace,
      ).copyWithPrevious(state);
    }
  }

  /// Ulangi pencarian dari awal (dipakai tombol retry).
  Future<void> refresh() async {
    state = const AsyncLoading<ResultSearchResponse?>().copyWithPrevious(state);

    try {
      final result = await _fetchSearch(arg, page: 1);
      state = AsyncData(result);
    } catch (e, stackTrace) {
      state = AsyncError<ResultSearchResponse?>(
        e,
        stackTrace,
      ).copyWithPrevious(state);
    }
  }
}
