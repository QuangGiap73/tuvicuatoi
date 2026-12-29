import 'package:dio/dio.dart';

import '../../../core/json/json_read.dart';

/// Loại lỗi để màn hình quyết định hướng dẫn người dùng.
enum KdErrorKind {
  /// Tham số gieo quẻ / câu hỏi không hợp lệ (400).
  invalidParams,
  loginRequired,
  insufficientCoins,
  notFound,

  /// Dữ liệu lưu quá lớn (413).
  tooLarge,

  /// Câu hỏi ngoài phạm vi Kinh Dịch hoặc bị chặn (422).
  outOfScope,
  rateLimited,

  /// Dịch vụ AI / máy tính quẻ phía sau lỗi (502, 503, 504).
  upstream,
  server,
  timeout,
  offline,
  cancelled,
  unknown,
}

/// Lỗi của luồng Kinh Dịch, đã đổi sang tiếng Việt dễ hiểu.
class KdException implements Exception {
  const KdException(
    this.kind,
    this.message, {
    this.refunded = false,
    this.requiredCoins,
    this.coinBalance,
    this.shortfall,
    this.retryAfter,
    this.code,
  });

  final KdErrorKind kind;
  final String message;

  /// Máy chủ báo đã **hoàn Xu / lượt** cho lần luận giải thất bại này.
  final bool refunded;
  final int? requiredCoins;
  final int? coinBalance;
  final int? shortfall;

  /// Thời gian nên chờ (lỗi 429, nếu máy chủ cho biết).
  final Duration? retryAfter;
  final String? code;

  /// Nên cho thử lại ngay bằng nút.
  bool get canRetry => switch (kind) {
    KdErrorKind.timeout ||
    KdErrorKind.offline ||
    KdErrorKind.server ||
    KdErrorKind.upstream ||
    KdErrorKind.rateLimited ||
    KdErrorKind.unknown => true,
    _ => false,
  };

  @override
  String toString() => message;

  static const _refundNote = ' Xu của bạn đã được hoàn lại.';

  static const _tips = {
    KdErrorKind.invalidParams:
        'Thông tin gieo quẻ chưa hợp lệ. Hãy kiểm tra lại.',
    KdErrorKind.loginRequired: 'Hãy đăng nhập để dùng tính năng này.',
    KdErrorKind.insufficientCoins:
        'Số Xu của bạn chưa đủ cho lượt luận giải này.',
    KdErrorKind.notFound: 'Không tìm thấy lá quẻ này. Có thể nó đã bị xóa.',
    KdErrorKind.tooLarge: 'Dữ liệu lá quẻ quá lớn để lưu.',
    KdErrorKind.outOfScope:
        'Câu hỏi này nằm ngoài phạm vi Kinh Dịch. Hãy hỏi về một việc cụ thể bạn đang cân nhắc.',
    KdErrorKind.rateLimited:
        'Bạn thao tác hơi nhanh. Hãy chờ một lát rồi thử lại.',
    KdErrorKind.upstream:
        'Dịch vụ luận giải đang bận. Vui lòng thử lại sau ít phút.',
    KdErrorKind.server: 'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.',
    KdErrorKind.timeout: 'Kết nối quá chậm. Hãy kiểm tra mạng rồi thử lại.',
    KdErrorKind.offline:
        'Không có kết nối mạng. Hãy kiểm tra Wi-Fi hoặc dữ liệu di động.',
    KdErrorKind.cancelled: 'Đã hủy.',
    KdErrorKind.unknown: 'Có lỗi xảy ra. Vui lòng thử lại.',
  };

  /// Lỗi chuẩn của [kind] với lời mặc định tiếng Việt.
  factory KdException.of(
    KdErrorKind kind, {
    bool refunded = false,
    Duration? retryAfter,
  }) => KdException(
    kind,
    refunded ? '${_tips[kind]}$_refundNote' : _tips[kind]!,
    refunded: refunded,
    retryAfter: retryAfter,
  );

  /// Đổi lỗi mạng / lỗi HTTP của Dio. Câu chữ của máy chủ (tiếng Việt) được giữ
  /// cho lỗi 400 và 422 vì nó nêu đúng nguyên nhân (vd. "ngoài phạm vi").
  factory KdException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return KdException.of(KdErrorKind.cancelled);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return KdException.of(KdErrorKind.timeout);
      case DioExceptionType.connectionError:
        return KdException.of(KdErrorKind.offline);
      default:
        break;
    }
    final response = error.response;
    return KdException.fromResponse(
      response?.statusCode ?? 0,
      response?.data,
      retryAfter: _retryAfter(response),
    );
  }

  /// Lỗi từ mã trạng thái + thân phản hồi `{success:false, error, code, ...}`.
  factory KdException.fromResponse(
    int status,
    Object? body, {
    Duration? retryAfter,
  }) {
    final map = jsonMap(body);
    final serverText = jsonString(map['error'], jsonString(map['message']));
    final refunded = jsonBool(map['refunded']);
    final code = jsonStringOrNull(map['code']);
    final kind = switch (status) {
      400 => KdErrorKind.invalidParams,
      401 => KdErrorKind.loginRequired,
      402 => KdErrorKind.insufficientCoins,
      404 => KdErrorKind.notFound,
      413 => KdErrorKind.tooLarge,
      422 => KdErrorKind.outOfScope,
      429 => KdErrorKind.rateLimited,
      502 || 503 || 504 => KdErrorKind.upstream,
      >= 500 => KdErrorKind.server,
      _ => KdErrorKind.unknown,
    };
    // Lời của máy chủ nói đúng nguyên nhân với 400 và 422; các mã khác dùng
    // lời của app để câu chữ nhất quán.
    final useServer =
        (kind == KdErrorKind.invalidParams || kind == KdErrorKind.outOfScope) &&
        serverText.isNotEmpty;
    final text = useServer ? serverText : _tips[kind]!;
    return KdException(
      kind,
      refunded && !text.contains('hoàn') ? '$text$_refundNote' : text,
      refunded: refunded,
      requiredCoins: jsonIntOrNull(map['requiredCoins']),
      coinBalance: jsonIntOrNull(map['coinBalance']),
      shortfall: jsonIntOrNull(map['shortfall']),
      retryAfter: retryAfter,
      code: code,
    );
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final raw = response?.headers.value('retry-after');
    final seconds = int.tryParse(raw ?? '');
    return seconds == null || seconds <= 0 ? null : Duration(seconds: seconds);
  }
}
