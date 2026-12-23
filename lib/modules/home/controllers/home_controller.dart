import 'dart:async';

import '../../../core/exports/core.dart';
import '../../../core/services/public_service.dart';
import '../models/home_model.dart';

// ==========================================================
// PROVIDER — controller untuk GET /home/latest-branches
// ==========================================================
final homeLatestBranchesControllerProvider =
    AsyncNotifierProvider<
      HomeLatestBranchesController,
      HomeLatestBranchesResponse?
    >(HomeLatestBranchesController.new);

class HomeLatestBranchesController
    extends AsyncNotifier<HomeLatestBranchesResponse?> {
  CancelToken? _searchCancelToken;

  @override
  FutureOr<HomeLatestBranchesResponse?> build() async {
    ref.keepAlive();

    ref.onDispose(() {
      _searchCancelToken?.cancel('Provider disposed');
      _searchCancelToken = null;
    });

    return _fetchSearch();
  }

  Future<HomeLatestBranchesResponse> _fetchSearch() async {
    _searchCancelToken?.cancel('New search requested');
    final token = CancelToken();
    _searchCancelToken = token;

    final dio = ref.read(publicProvider);

    final response = await dio.get('/home/latest-branches', cancelToken: token);

    final responseData =
        response.data as Map<String, dynamic>? ?? <String, dynamic>{};

    return HomeLatestBranchesResponse.fromJson(responseData);
  }

  /// Ulangi pencarian dari awal (dipakai tombol retry).
  Future<void> refresh() async {
    state = const AsyncLoading<HomeLatestBranchesResponse?>().copyWithPrevious(
      state,
    );

    try {
      final result = await _fetchSearch();
      state = AsyncData(result);
    } catch (e, stackTrace) {
      state = AsyncError<HomeLatestBranchesResponse?>(
        e,
        stackTrace,
      ).copyWithPrevious(state);
    }
  }
}

// ==========================================================
// PROVIDER — controller untuk GET /home/promotions
// ==========================================================
final homePromotionsControllerProvider =
    AsyncNotifierProvider<
      HomePromotionsController,
      HomePromotionsResponse?
    >(HomePromotionsController.new);

class HomePromotionsController extends AsyncNotifier<HomePromotionsResponse?> {
  CancelToken? _searchCancelToken;

  @override
  FutureOr<HomePromotionsResponse?> build() async {
    ref.keepAlive();

    ref.onDispose(() {
      _searchCancelToken?.cancel('Provider disposed');
      _searchCancelToken = null;
    });

    return _fetchSearch();
  }

  Future<HomePromotionsResponse> _fetchSearch() async {
    _searchCancelToken?.cancel('New search requested');
    final token = CancelToken();
    _searchCancelToken = token;

    final dio = ref.read(publicProvider);

    final response = await dio.get('/home/promotions', cancelToken: token);

    final responseData =
        response.data as Map<String, dynamic>? ?? <String, dynamic>{};

    return HomePromotionsResponse.fromJson(responseData);
  }
}
