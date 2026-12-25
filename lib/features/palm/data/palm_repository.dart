import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../../../core/network/v1_session.dart';
import '../../auth/presentation/providers/v1_session_provider.dart';
import '../domain/palm_analysis.dart';
import '../domain/palm_billing.dart';
import '../domain/palm_enums.dart';
import '../domain/palm_error.dart';
import '../domain/palm_json.dart';
import '../domain/palm_reading.dart';
import '../domain/palm_scan.dart';

/// Thông tin người xem gửi kèm khi phân tích và luận giải.
class PalmProfile {
  const PalmProfile({
    required this.gender,
    required this.hand,
    this.birthYear,
    this.birthMonth,
    this.birthDay,
  });

  final PalmGender gender;
  final PalmHand hand;
  final int? birthYear;
  final int? birthMonth;
  final int? birthDay;

  /// Năm/tháng/ngày sinh chỉ gửi khi đủ bộ: có tháng mới có ngày.
  Map<String, Object?> toJson(String scanId) => {
    'scan_id': scanId,
    'gender': gender.apiValue,
    'hand_scanned': hand.apiValue,
    'engine_version': 'v2',
    'locale': 'vi',
    if (birthYear != null) 'birth_year': birthYear,
    if (birthYear != null && birthMonth != null) 'birth_month': birthMonth,
    if (birthYear != null && birthMonth != null && birthDay != null)
      'birth_day': birthDay,
  };
}

/// API chỉ tay `/v1/palm/*`.
///
/// Nhận lỗi mạng/máy chủ và trả về [PalmException] tiếng Việt. Ảnh tải lên là
/// ảnh sinh trắc học: repository không lưu ảnh xuống đĩa.
class PalmRepository {
  PalmRepository(this._dio, this._session);

  final Dio _dio;
  final V1Session _session;

  /// Tải ảnh và cắt vùng lòng bàn tay (nhanh).
  static const _uploadTimeout = Duration(seconds: 60);

  /// Phân tích đường nét bằng mạng nơ-ron: có thể lâu hơn mặc định.
  static const _analyzeTimeout = Duration(seconds: 60);
  static const _interpretTimeout = Duration(seconds: 90);

  Future<T> _call<T>(
    String method,
    String path,
    T Function(Map<String, dynamic> body) parse, {
    Future<Object?> Function()? data,
    Map<String, Object?>? query,
    Duration? timeout,
    CancelToken? cancelToken,
    String prefix = '/v1/palm',
  }) async {
    try {
      return await _session.run((jwt) async {
        final response = await _dio.request<Object?>(
          '$prefix$path',
          // Dựng lại dữ liệu mỗi lần gửi: FormData chỉ gửi được một lần.
          data: data == null ? null : await data(),
          queryParameters: query,
          cancelToken: cancelToken,
          options: Options(
            method: method,
            headers: {'Authorization': 'Bearer $jwt'},
            receiveTimeout: timeout,
            sendTimeout: timeout,
          ),
        );
        final body = response.data;
        // Một số API trả thẳng danh sách JSON: gói lại thành {items: [...]}.
        if (body is List) return parse({'items': body});
        if (body is! Map) throw PalmException.of(PalmErrorKind.server);
        return parse(Map<String, dynamic>.from(body));
      });
    } on SessionExpiredException {
      throw PalmException.of(PalmErrorKind.sessionExpired);
    } on DioException catch (error) {
      throw PalmException.fromDio(error);
    }
  }

  /// Tải ảnh bàn tay lên. [filePath] là ảnh đã thu nhỏ và nén sẵn.
  Future<PalmUpload> upload(String filePath, {CancelToken? cancelToken}) =>
      _call(
        'POST',
        '/upload',
        PalmUpload.fromJson,
        timeout: _uploadTimeout,
        cancelToken: cancelToken,
        data: () async => FormData.fromMap({
          'file': await MultipartFile.fromFile(
            filePath,
            filename: filePath.split(RegExp(r'[/\\]')).last,
          ),
        }),
      );

  Future<PalmAnalysis> analyze(
    String scanId,
    PalmProfile profile, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/analyze',
    PalmAnalysis.fromJson,
    data: () async => profile.toJson(scanId),
    timeout: _analyzeTimeout,
    cancelToken: cancelToken,
  );

  Future<PalmReading> interpret(
    String scanId,
    PalmProfile profile, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/interpret',
    PalmReading.fromJson,
    data: () async => profile.toJson(scanId),
    timeout: _interpretTimeout,
    cancelToken: cancelToken,
  );

  Future<PalmHistoryPage> history({
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  }) => _call(
    'GET',
    '/history',
    PalmHistoryPage.fromJson,
    query: {'limit': limit, 'offset': offset},
    cancelToken: cancelToken,
  );

  /// Chi tiết lần quét kèm phân tích và luận giải đã lưu; trả luôn URL ảnh
  /// mới (URL cũ hết hạn sau ~15 phút).
  Future<PalmScanDetail> scan(String scanId, {CancelToken? cancelToken}) =>
      _call(
        'GET',
        '/scans/$scanId',
        PalmScanDetail.fromJson,
        cancelToken: cancelToken,
      );

  Future<PalmScanSummary> rename(String scanId, String title) => _call(
    'PATCH',
    '/scans/$scanId',
    PalmScanSummary.fromJson,
    data: () async => {'title_label': title.trim()},
  );

  /// Xóa một lần quét cùng ảnh liên quan.
  Future<void> delete(String scanId) =>
      _call('DELETE', '/scans/$scanId', (_) {});

  static const _billing = '/v1/billing';

  /// Các gói mở khóa; có [scanId] thì mỗi gói cho biết đã mở khóa chưa. Máy chủ
  /// trả một danh sách JSON (không bọc trong đối tượng).
  Future<List<PalmProduct>> products(
    String scanId, {
    CancelToken? cancelToken,
  }) => _call(
    'GET',
    '/products',
    (body) => jsonMaps(body['items']).map(PalmProduct.fromJson).toList(),
    query: {'scan_id': scanId},
    cancelToken: cancelToken,
    prefix: _billing,
  );

  /// Báo giá mở khóa bằng Xu (chưa trừ Xu).
  Future<PalmCoinQuote> quote(
    String scanId,
    String skuCode, {
    CancelToken? cancelToken,
  }) => _call(
    'POST',
    '/coin-quote',
    PalmCoinQuote.fromJson,
    data: () async => {'scan_id': scanId, 'sku_code': skuCode},
    cancelToken: cancelToken,
    prefix: _billing,
  );

  /// Trừ Xu và mở khóa. [expectedCost] là giá đã báo giá: nếu giá đổi, máy
  /// chủ từ chối thay vì trừ nhiều hơn người dùng đã đồng ý.
  Future<PalmCheckout> checkout(
    String scanId,
    String skuCode, {
    required int expectedCost,
  }) => _call(
    'POST',
    '/coin-checkout',
    PalmCheckout.fromJson,
    data: () async => {
      'scan_id': scanId,
      'sku_code': skuCode,
      'expected_cost': expectedCost,
    },
    timeout: _interpretTimeout,
    prefix: _billing,
  );

  /// Xóa toàn bộ lần quét; trả số lần quét đã xóa.
  Future<int> deleteAll() =>
      _call('DELETE', '/scans', (body) => jsonInt(body['deleted_scans_count']));
}

final palmRepositoryProvider = Provider<PalmRepository>((ref) {
  return PalmRepository(ref.watch(dioProvider), ref.watch(v1SessionProvider));
});
