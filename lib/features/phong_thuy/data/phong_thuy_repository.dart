import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json/json_read.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/pt_advice.dart';
import '../domain/pt_analysis.dart';
import '../domain/pt_entitlement.dart';
import '../domain/pt_error.dart';
import '../domain/pt_request.dart';

/// API Phong Thủy `/api/phong-thuy/*` (cùng hệ với Lá số: dùng phiên đăng nhập
/// hiện có).
///
/// Mọi lỗi mạng / máy chủ / dữ liệu lạ đều thành [PtException] tiếng Việt.
///
/// **Hai lệnh trừ Xu thật:** [advise] (300 Xu) và [purchasePack5] (1.200 Xu).
/// Test chỉ được dùng bộ giả; không gọi chúng bằng tài khoản thật. Repository
/// **không ghi log** ghi chú của người dùng.
///
/// Không dùng `GET luu-nien/{year}` (phân tích đã kèm Lưu niên) và
/// `GET tables` (bảng 24 Sơn đã có sẵn trong app).
class PhongThuyRepository {
  const PhongThuyRepository(this._dio);

  final Dio _dio;

  /// Tư vấn AI có thể chạy lâu hơn mặc định (15 giây).
  static const _adviseTimeout = Duration(seconds: 90);

  Future<T> _call<T>(
    String method,
    String path,
    T Function(Object? body) parse, {
    Object? data,
    Duration? timeout,
    CancelToken? cancelToken,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: data,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      );
    } on DioException catch (e) {
      throw PtException.fromDio(e);
    }
    final body = response.data;
    // Máy chủ trả `success:false` cùng mã 200 là hiếm, vẫn coi là lỗi.
    if (body is Map && body['success'] == false) {
      throw PtException.fromResponse(response.statusCode ?? 400, body);
    }
    try {
      return parse(body);
    } on FormatException {
      throw PtException.of(PtErrorKind.server);
    }
  }

  /// Phân tích ngôi nhà (miễn phí, công khai, tính 100% bằng thuật toán).
  Future<PtAnalysis> analyze(
    PtAnalyzeRequest request, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/phong-thuy/analyze',
    (body) {
      final data = jsonMap(jsonMap(body)['data']);
      if (data.isEmpty) throw const FormatException('Thiếu kết quả.');
      return PtAnalysis.fromJson(data);
    },
    data: request.toJson(),
    cancelToken: cancelToken,
  );

  /// Giá, số dư và nguồn trừ phí của lượt tư vấn kế tiếp. Khách chưa đăng
  /// nhập vẫn gọi được (nhận `login_required`).
  Future<PtEntitlement> entitlement({CancelToken? cancelToken}) => _call(
    'GET',
    '/phong-thuy/entitlement/',
    _entitlement,
    cancelToken: cancelToken,
  );

  /// Tư vấn bài trí bằng AI. **Trừ Xu / lượt thật**; máy chủ tự hoàn khi lỗi.
  Future<PtAdvice> advise(
    PtAdviseRequest request, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/phong-thuy/advise/',
    (body) {
      final data = jsonMap(jsonMap(body)['data']);
      if (data.isEmpty) throw const FormatException('Thiếu bài tư vấn.');
      return PtAdvice.fromJson(data);
    },
    data: request.toJson(),
    timeout: _adviseTimeout,
    cancelToken: cancelToken,
  );

  /// Mua combo 5 lượt. **Trừ 1.200 Xu thật.** Trả quyền lợi mới.
  Future<PtEntitlement> purchasePack5({CancelToken? cancelToken}) => _call(
    'POST',
    '/phong-thuy/purchase-pack5/',
    _entitlement,
    data: const <String, Object?>{},
    cancelToken: cancelToken,
  );

  static PtEntitlement _entitlement(Object? body) {
    final root = jsonMap(body);
    final data = root['data'];
    return PtEntitlement.fromJson(data is Map ? jsonMap(data) : root);
  }
}

final phongThuyRepositoryProvider = Provider<PhongThuyRepository>(
  (ref) => PhongThuyRepository(ref.watch(dioProvider)),
);
