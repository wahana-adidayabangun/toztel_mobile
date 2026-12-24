import 'dart:async';

import '../../../core/exports/core.dart';
import '../../../core/services/network_service.dart';
import '../models/my_booking_model.dart';

final myBookingControllerProvider =
    AsyncNotifierProvider<MyBookingController, MyBookingResponse?>(
      MyBookingController.new,
    );

class MyBookingController extends AsyncNotifier<MyBookingResponse?> {
  CancelToken? _cancelToken;
  bool _loadingMore = false;
  int _requestId = 0;

  @override
  FutureOr<MyBookingResponse?> build() async {
    ref.keepAlive();

    ref.onDispose(() {
      _cancelToken?.cancel('Provider disposed');
      _cancelToken = null;
    });

    return _fetch(page: 1);
  }

  Future<MyBookingResponse> _fetch({int page = 1}) async {
    final requestId = ++_requestId;
    _cancelToken?.cancel('New request');

    final token = CancelToken();
    _cancelToken = token;

    final dio = ref.read(dioProvider);
    final response = await dio.get(
      '/my-bookings',
      queryParameters: {'page': page},
      cancelToken: token,
    );

    if (requestId != _requestId) {
      throw const _StaleRequestException();
    }

    final data = response.data as Map<String, dynamic>? ?? {};
    return MyBookingResponse.fromJson(data);
  }

  Future<void> loadNextPage() async {
    if (_loadingMore) return;

    final current = state.value;
    if (current == null || !current.pagination.hasNext) return;

    _loadingMore = true;
    state = const AsyncLoading<MyBookingResponse?>().copyWithPrevious(state);

    try {
      final next = await _fetch(page: current.pagination.currentPage + 1);
      final merged = MyBookingResponse(
        data: [...current.data, ...next.data],
        pagination: next.pagination,
      );
      state = AsyncData(merged);
    } catch (error, stackTrace) {
      if (error is _StaleRequestException) return;
      state = AsyncError<MyBookingResponse?>(
        error,
        stackTrace,
      ).copyWithPrevious(state);
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> refresh() async {
    _loadingMore = false;
    state = const AsyncLoading<MyBookingResponse?>().copyWithPrevious(state);

    try {
      final result = await _fetch(page: 1);
      state = AsyncData(result);
    } catch (error, stackTrace) {
      if (error is _StaleRequestException) return;
      state = AsyncError<MyBookingResponse?>(
        error,
        stackTrace,
      ).copyWithPrevious(state);
    }
  }
}

class _StaleRequestException implements Exception {
  const _StaleRequestException();
}
