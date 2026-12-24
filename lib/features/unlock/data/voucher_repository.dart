import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../domain/voucher_quote.dart';

class VoucherException implements Exception {
  const VoucherException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// `POST /api/monetization/vouchers/validate/`: máy chủ tính giá sau ưu đãi,
/// app không tự suy ra số Xu giảm.
class VoucherRepository {
  const VoucherRepository(this._dio);
  final Dio _dio;

  Future<VoucherQuote> validate({
    required String code,
    required String featureKey,
    required int originalCost,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '/monetization/vouchers/validate/',
        data: {
          'code': code.trim(),
          'featureKey': featureKey,
          'originalCost': originalCost,
        },
        cancelToken: cancelToken,
      );
      final body = response.data;
      final voucher = body is Map ? body['voucher'] : null;
      if (body is! Map || body['success'] != true || voucher is! Map) {
        throw VoucherException(_message(body) ?? 'Mã ưu đãi không hợp lệ.');
      }
      return VoucherQuote.fromJson(Map<String, dynamic>.from(voucher));
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      throw VoucherException(
        _message(error.response?.data) ?? error.userMessage,
      );
    }
  }

  /// Lỗi của máy chủ có dạng `{error: {message}}` hoặc `{error: "..."}`.
  static String? _message(Object? body) {
    if (body is! Map) return null;
    final error = body['error'] ?? body['message'] ?? body['detail'];
    final value = error is Map ? error['message'] : error;
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}

final voucherRepositoryProvider = Provider<VoucherRepository>(
  (ref) => VoucherRepository(ref.watch(dioProvider)),
);
