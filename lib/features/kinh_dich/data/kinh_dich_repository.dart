import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json/json_read.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/kd_cast.dart';
import '../domain/kd_cast_request.dart';
import '../domain/kd_entitlement.dart';
import '../domain/kd_error.dart';
import '../domain/kd_hexagram.dart';
import '../domain/kd_hexagram_detail.dart';
import '../domain/kd_interpretation.dart';
import '../domain/kd_reading.dart';

/// API Kinh Dịch `/api/kinh-dich/*` (cùng hệ với Lá số: dùng phiên đăng nhập
/// hiện có, không cần JWT `v1`).
///
/// Mọi lỗi mạng / máy chủ / dữ liệu lạ đều thành [KdException] tiếng Việt.
///
/// **Hai lệnh trừ Xu thật:** [interpret] (250 Xu) và [purchasePack5]
/// (1.000 Xu). Test chỉ được dùng bộ giả; không gọi chúng bằng tài khoản thật.
/// Repository **không ghi log** câu hỏi của người dùng.
class KinhDichRepository {
  const KinhDichRepository(this._dio);

  final Dio _dio;

  /// Luận giải AI có thể chạy lâu hơn mặc định (15 giây).
  static const _interpretTimeout = Duration(seconds: 90);

  Future<T> _call<T>(
    String method,
    String path,
    T Function(Object? body) parse, {
    Object? data,
    Map<String, Object?>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      );
    } on DioException catch (e) {
      throw KdException.fromDio(e);
    }
    final body = response.data;
    // Máy chủ trả `success:false` cùng mã 200 là hiếm, vẫn coi là lỗi.
    if (body is Map && body['success'] == false) {
      throw KdException.fromResponse(response.statusCode ?? 400, body);
    }
    try {
      return parse(body);
    } on FormatException {
      throw KdException.of(KdErrorKind.server);
    }
  }

  /// Lập quẻ (miễn phí, công khai).
  Future<KdCast> cast(KdCastRequest request, {CancelToken? cancelToken}) =>
      _call(
        'POST',
        '/kinh-dich/cast',
        KdCast.fromBody,
        data: request.toJson(),
        cancelToken: cancelToken,
      );

  /// 64 quẻ của thư viện (công khai).
  Future<List<KdHexagram>> hexagrams({CancelToken? cancelToken}) => _call(
    'GET',
    '/kinh-dich/hexagrams',
    (body) {
      final list = [
        for (final m in jsonMaps(jsonMap(body)['data'])) KdHexagram.fromJson(m),
      ];
      if (list.isEmpty) throw const FormatException('Thư viện quẻ trống.');
      return list;
    },
    cancelToken: cancelToken,
  );

  /// Chi tiết một quẻ: quái từ, 6 hào từ, Nạp Giáp tĩnh (công khai).
  Future<KdHexagramDetail> hexagram(int id, {CancelToken? cancelToken}) =>
      _call(
        'GET',
        '/kinh-dich/hexagrams/$id',
        (body) => KdHexagramDetail.fromJson(jsonMap(jsonMap(body)['data'])),
        cancelToken: cancelToken,
      );

  /// Giá, số dư và nguồn trừ phí của lượt luận giải kế tiếp (cần đăng nhập).
  Future<KdEntitlement> entitlement({CancelToken? cancelToken}) => _call(
    'GET',
    '/kinh-dich/entitlement/',
    _entitlement,
    cancelToken: cancelToken,
  );

  /// Luận giải AI. **Trừ Xu / lượt thật**; máy chủ tự hoàn khi lỗi.
  Future<KdInterpretation> interpret(
    KdInterpretRequest request, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/kinh-dich/interpret/',
    KdInterpretation.fromBody,
    data: request.toJson(),
    timeout: _interpretTimeout,
    cancelToken: cancelToken,
  );

  /// Mua combo 5 lượt. **Trừ 1.000 Xu thật.** Trả quyền lợi mới.
  Future<KdEntitlement> purchasePack5({CancelToken? cancelToken}) => _call(
    'POST',
    '/kinh-dich/purchase-pack5/',
    _entitlement,
    cancelToken: cancelToken,
  );

  /// Một trang sổ quẻ đã lưu.
  Future<KdReadingPage> readings({
    String? domain,
    String? method,
    String? query,
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) => _call(
    'GET',
    '/kinh-dich/readings/',
    (body) => KdReadingPage.fromJson(jsonMap(body)),
    query: {
      'page': page,
      'pageSize': pageSize,
      if (domain != null && domain.isNotEmpty) 'domain': domain,
      if (method != null && method.isNotEmpty) 'method': method,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    },
    cancelToken: cancelToken,
  );

  /// Lưu mới hoặc cập nhật (khi có `id`). Trả mã của lá quẻ đã lưu.
  Future<String> saveReading(
    KdSaveRequest request, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/kinh-dich/readings/',
    (body) {
      final id = jsonString(jsonMap(jsonMap(body)['data'])['id']);
      if (id.isEmpty) throw const FormatException('Thiếu mã lá quẻ.');
      return id;
    },
    data: request.toJson(),
    cancelToken: cancelToken,
  );

  /// Mở lại một lá quẻ đã lưu.
  Future<KdReadingDetail> reading(String id, {CancelToken? cancelToken}) =>
      _call(
        'GET',
        '/kinh-dich/readings/${Uri.encodeComponent(id)}/',
        KdReadingDetail.fromBody,
        cancelToken: cancelToken,
      );

  /// Xóa một lá quẻ đã lưu.
  Future<void> deleteReading(String id, {CancelToken? cancelToken}) => _call(
    'DELETE',
    '/kinh-dich/readings/${Uri.encodeComponent(id)}/',
    (_) {},
    cancelToken: cancelToken,
  );

  static KdEntitlement _entitlement(Object? body) {
    final root = jsonMap(body);
    final data = root['data'];
    return KdEntitlement.fromJson(data is Map ? jsonMap(data) : root);
  }
}

final kinhDichRepositoryProvider = Provider<KinhDichRepository>(
  (ref) => KinhDichRepository(ref.watch(dioProvider)),
);
