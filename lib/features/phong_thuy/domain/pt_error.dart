import 'package:dio/dio.dart';

import '../../../core/json/json_read.dart';

/// Loại lỗi để màn hình quyết định hướng dẫn người dùng.
enum PtErrorKind {
  /// Góc / năm / ngày sinh / số đo phòng không hợp lệ (400).
  invalidParams,
  loginRequired,
  insufficientCoins,

  /// Dữ liệu gửi lên quá lớn (413).
  tooLarge,

  /// Ghi chú ngoài phạm vi tư vấn nhà ở hoặc bị chặn (422).
  outOfScope,
  rateLimited,

  /// Máy tính Phong Thủy / dịch vụ AI phía sau lỗi (502, 503, 504).
  upstream,
  server,
  timeout,
  offline,
  cancelled,
  unknown,
}

/// Lỗi của luồng Phong Thủy, đã đổi sang tiếng Việt dễ hiểu.
class PtException implements Exception {
  const PtException(
    this.kind,
    this.message, {
    this.refunded = false,
    this.requiredCoins,
    this.coinBalance,
    this.shortfall,
    this.pack5Cost,
    this.retryAfter,
    this.code,
  });

  final PtErrorKind kind;
  final String message;

  /// Máy chủ báo đã **hoàn Xu / lượt** cho lần tư vấn thất bại này.
  final bool refunded;
  final int? requiredCoins;
  final int? coinBalance;
  final int? shortfall;

  /// Giá combo 5 lượt (có trong lỗi 401/402 để gợi ý mua).
  final int? pack5Cost;

  /// Thời gian nên chờ (lỗi 429, nếu máy chủ cho biết).
  final Duration? retryAfter;
  final String? code;

  /// Nên cho thử lại ngay bằng nút.
  bool get canRetry => switch (kind) {
    PtErrorKind.timeout ||
    PtErrorKind.offline ||
    PtErrorKind.server ||
    PtErrorKind.upstream ||
    PtErrorKind.rateLimited ||
    PtErrorKind.unknown => true,
    _ => false,
  };

  @override
  String toString() => message;

  static const _refundNote = ' Xu của bạn đã được hoàn lại.';

  static const _tips = {
    PtErrorKind.invalidParams:
        'Thông số la bàn hoặc ngày sinh chưa hợp lệ. Hãy kiểm tra lại.',
    PtErrorKind.loginRequired: 'Hãy đăng nhập để nhận tư vấn Phong Thủy.',
    PtErrorKind.insufficientCoins: 'Số Xu của bạn chưa đủ cho lượt tư vấn này.',
    PtErrorKind.tooLarge: 'Dữ liệu quá lớn để gửi.',
    PtErrorKind.outOfScope:
        'Ghi chú này nằm ngoài phạm vi tư vấn không gian sống. Hãy mô tả việc bài trí trong nhà bạn.',
    PtErrorKind.rateLimited:
        'Bạn thao tác hơi nhanh. Hãy chờ một lát rồi thử lại.',
    PtErrorKind.upstream:
        'Dịch vụ tư vấn đang bận. Vui lòng thử lại sau ít phút.',
    PtErrorKind.server: 'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.',
    PtErrorKind.timeout: 'Kết nối quá chậm. Hãy kiểm tra mạng rồi thử lại.',
    PtErrorKind.offline:
        'Không có kết nối mạng. Hãy kiểm tra Wi-Fi hoặc dữ liệu di động.',
    PtErrorKind.cancelled: 'Đã hủy.',
    PtErrorKind.unknown: 'Có lỗi xảy ra. Vui lòng thử lại.',
  };

  /// Lỗi chuẩn của [kind] với lời mặc định tiếng Việt.
  factory PtException.of(
    PtErrorKind kind, {
    bool refunded = false,
    Duration? retryAfter,
  }) => PtException(
    kind,
    refunded ? '${_tips[kind]}$_refundNote' : _tips[kind]!,
    refunded: refunded,
    retryAfter: retryAfter,
  );

  /// Đổi lỗi mạng / lỗi HTTP của Dio.
  factory PtException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return PtException.of(PtErrorKind.cancelled);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return PtException.of(PtErrorKind.timeout);
      case DioExceptionType.connectionError:
        return PtException.of(PtErrorKind.offline);
      default:
        break;
    }
    final response = error.response;
    return PtException.fromResponse(
      response?.statusCode ?? 0,
      response?.data,
      retryAfter: _retryAfter(response),
    );
  }

  /// Lỗi từ mã trạng thái + thân phản hồi `{success:false, error, code, ...}`.
  factory PtException.fromResponse(
    int status,
    Object? body, {
    Duration? retryAfter,
  }) {
    final map = jsonMap(body);
    final serverText = jsonString(map['error'], jsonString(map['message']));
    final refunded = jsonBool(map['refunded']);
    final kind = switch (status) {
      400 => PtErrorKind.invalidParams,
      401 => PtErrorKind.loginRequired,
      402 => PtErrorKind.insufficientCoins,
      413 => PtErrorKind.tooLarge,
      422 => PtErrorKind.outOfScope,
      429 => PtErrorKind.rateLimited,
      502 || 503 || 504 => PtErrorKind.upstream,
      >= 500 => PtErrorKind.server,
      _ => PtErrorKind.unknown,
    };
    // Lời máy chủ nói đúng nguyên nhân với 400 và 422 ("Sơn 'abc' không thuộc
    // 24 Sơn", "ghi chú … ngoài phạm vi"); mã khác dùng lời của app.
    final useServer =
        (kind == PtErrorKind.invalidParams || kind == PtErrorKind.outOfScope) &&
        serverText.isNotEmpty;
    final text = useServer ? serverText : _tips[kind]!;
    return PtException(
      kind,
      refunded && !text.contains('hoàn') ? '$text$_refundNote' : text,
      refunded: refunded,
      requiredCoins: jsonIntOrNull(map['requiredCoins']),
      coinBalance: jsonIntOrNull(map['coinBalance']),
      shortfall: jsonIntOrNull(map['shortfall']),
      pack5Cost: jsonIntOrNull(map['pack5Cost']),
      retryAfter: retryAfter,
      code: jsonStringOrNull(map['code']),
    );
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final raw = response?.headers.value('retry-after');
    final seconds = int.tryParse(raw ?? '');
    return seconds == null || seconds <= 0 ? null : Duration(seconds: seconds);
  }
}
