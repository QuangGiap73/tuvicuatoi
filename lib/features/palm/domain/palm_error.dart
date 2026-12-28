import 'package:dio/dio.dart';

/// Loại lỗi để màn hình quyết định hướng dẫn người dùng.
enum PalmErrorKind {
  blurry,
  noHand,
  handMismatch,
  fileTooLarge,
  unsupportedFormat,
  permissionDenied,
  rateLimited,
  notFound,
  forbidden,
  alreadyUnlocked,
  sessionExpired,
  insufficientCoins,

  /// Mã ưu đãi sai, hết hạn hoặc không áp dụng được cho đơn này.
  invalidCoupon,

  /// Giọng đọc chưa được mở quyền nghe cho lần quét này.
  audioLocked,
  timeout,
  offline,
  cancelled,
  server,
  unknown,
}

/// Lỗi của luồng chỉ tay, đã đổi sang tiếng Việt dễ hiểu.
class PalmException implements Exception {
  const PalmException(this.kind, this.message, {this.retryAfter});

  final PalmErrorKind kind;
  final String message;

  /// Thời gian phải chờ (lỗi 429).
  final Duration? retryAfter;

  /// Lỗi nên cho thử lại ngay bằng nút, không cần đổi ảnh.
  bool get canRetry => switch (kind) {
    PalmErrorKind.timeout ||
    PalmErrorKind.offline ||
    PalmErrorKind.server ||
    PalmErrorKind.unknown ||
    PalmErrorKind.rateLimited => true,
    _ => false,
  };

  /// Lỗi do ảnh: cần chọn hoặc chụp ảnh khác.
  bool get needsNewPhoto => switch (kind) {
    PalmErrorKind.blurry ||
    PalmErrorKind.noHand ||
    PalmErrorKind.handMismatch ||
    PalmErrorKind.fileTooLarge ||
    PalmErrorKind.unsupportedFormat => true,
    _ => false,
  };

  @override
  String toString() => message;

  static const _tips = {
    PalmErrorKind.blurry:
        'Ảnh chụp bị mờ hoặc rung tay. Hãy giữ chắc điện thoại, đủ sáng và chụp lại.',
    PalmErrorKind.noHand:
        'Không nhận diện được bàn tay trong ảnh. Hãy mở rộng lòng bàn tay và đặt vào giữa khung hình.',
    PalmErrorKind.handMismatch:
        'Bàn tay trong ảnh không khớp với tay bạn đã chọn. Hãy kiểm tra lại tay trái hoặc tay phải.',
    PalmErrorKind.fileTooLarge: 'Ảnh quá lớn. Vui lòng chọn ảnh dưới 15MB.',
    PalmErrorKind.unsupportedFormat:
        'Định dạng ảnh không được hỗ trợ. Vui lòng dùng ảnh JPG, PNG, WEBP hoặc HEIC.',
    PalmErrorKind.permissionDenied:
        'Ứng dụng chưa được cấp quyền dùng camera hoặc ảnh. Hãy bật quyền trong Cài đặt của điện thoại.',
    PalmErrorKind.rateLimited:
        'Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút.',
    PalmErrorKind.notFound:
        'Lần quét không còn tồn tại hoặc đã hết thời hạn lưu trữ an toàn. Hãy quét lại.',
    PalmErrorKind.forbidden:
        'Bạn không có quyền xem lần quét này. Hãy đăng nhập lại và thử lại.',
    PalmErrorKind.alreadyUnlocked:
        'Lần quét này đã được mở khóa đầy đủ, bạn không cần mở lại.',
    PalmErrorKind.sessionExpired:
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để tiếp tục.',
    PalmErrorKind.insufficientCoins: 'Số Xu của bạn chưa đủ để mở khóa.',
    PalmErrorKind.invalidCoupon:
        'Mã ưu đãi không hợp lệ hoặc không áp dụng được cho đơn này.',
    PalmErrorKind.audioLocked:
        'Giọng đọc chưa được mở khóa cho lần quét này. Hãy mở khóa trọn bộ hoặc chia sẻ để nghe.',
    PalmErrorKind.timeout: 'Kết nối quá thời gian. Vui lòng thử lại.',
    PalmErrorKind.offline:
        'Không có kết nối mạng. Hãy kiểm tra mạng rồi thử lại.',
    PalmErrorKind.cancelled: 'Đã hủy.',
    PalmErrorKind.server: 'Máy chủ đang bận. Vui lòng thử lại sau giây lát.',
    PalmErrorKind.unknown: 'Đã xảy ra lỗi. Vui lòng thử lại.',
  };

  static PalmException of(PalmErrorKind kind, {Duration? retryAfter}) =>
      PalmException(kind, _tips[kind]!, retryAfter: retryAfter);

  /// Đổi lỗi mạng/máy chủ sang [PalmException].
  ///
  /// Máy chủ thật không phải lúc nào cũng gửi `error_code`, nên ưu tiên mã
  /// lỗi nếu có, rồi mới đến mã HTTP và nội dung `detail`.
  factory PalmException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return of(PalmErrorKind.cancelled);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return of(PalmErrorKind.timeout);
      case DioExceptionType.connectionError:
        return of(PalmErrorKind.offline);
      default:
        break;
    }
    final status = error.response?.statusCode ?? 0;
    final body = error.response?.data;
    final map = body is Map ? body : const {};
    final code = '${map['error_code'] ?? ''}'.toUpperCase();
    final detail = _detailText(map['detail'] ?? map['message']);

    final byCode = _byCode[code];
    if (byCode != null) {
      return of(byCode, retryAfter: _retryAfter(error.response));
    }
    if (_isCouponProblem(status, code, detail)) {
      return detail.isEmpty
          ? of(PalmErrorKind.invalidCoupon)
          : PalmException(PalmErrorKind.invalidCoupon, detail);
    }
    switch (status) {
      case 401:
        return of(PalmErrorKind.sessionExpired);
      case 402:
        return of(PalmErrorKind.insufficientCoins);
      case 403:
        // Giọng đọc bị khóa trả 403 kèm lời nhắc "mở khóa giọng đọc".
        if (detail.toLowerCase().contains('giọng đọc')) {
          return of(PalmErrorKind.audioLocked);
        }
        return of(PalmErrorKind.forbidden);
      case 404:
        return of(PalmErrorKind.notFound);
      case 409:
        return of(PalmErrorKind.alreadyUnlocked);
      case 413:
        return of(PalmErrorKind.fileTooLarge);
      case 415:
        return of(PalmErrorKind.unsupportedFormat);
      case 429:
        return of(
          PalmErrorKind.rateLimited,
          retryAfter: _retryAfter(error.response),
        );
      case 400:
      case 422:
        final kind = _kindOfText(detail);
        if (kind != null) return of(kind);
        // Không đoán được nguyên nhân: dùng lời máy chủ nếu là tiếng Việt rõ.
        if (detail.isNotEmpty) {
          return PalmException(PalmErrorKind.unknown, detail);
        }
        return of(PalmErrorKind.unknown);
    }
    if (status >= 500) return of(PalmErrorKind.server);
    return of(PalmErrorKind.unknown);
  }

  static const _byCode = {
    'ERR_PALM_001': PalmErrorKind.fileTooLarge,
    'ERR_PALM_002': PalmErrorKind.unsupportedFormat,
    'ERR_PALM_003': PalmErrorKind.blurry,
    'ERR_PALM_004': PalmErrorKind.noHand,
    'ERR_PALM_006': PalmErrorKind.notFound,
    'ERR_BILL_005': PalmErrorKind.alreadyUnlocked,
    'ERR_AUTH_005': PalmErrorKind.sessionExpired,
    'ERR_RATE_LIMIT': PalmErrorKind.rateLimited,
  };

  /// Lỗi của mã ưu đãi (sai, hết hạn, hết lượt...). Chỉ xét lỗi do yêu cầu
  /// (4xx) để không nhầm với lỗi hệ thống; ưu tiên mã lỗi, rồi mới đến nội dung.
  static bool _isCouponProblem(int status, String code, String detail) {
    if (status != 400 && status != 404 && status != 409 && status != 422) {
      return false;
    }
    if (code.contains('COUPON') || code.contains('VOUCHER')) return true;
    final t = detail.toLowerCase();
    return t.contains('mã giảm giá') ||
        t.contains('mã ưu đãi') ||
        t.contains('mã khuyến mãi') ||
        t.contains('coupon') ||
        t.contains('voucher');
  }

  /// Đọc nguyên nhân từ nội dung tiếng Việt khi máy chủ không gửi mã lỗi.
  static PalmErrorKind? _kindOfText(String text) {
    final t = text.toLowerCase();
    if (t.contains('mờ') || t.contains('rung') || t.contains('độ nét')) {
      return PalmErrorKind.blurry;
    }
    if (t.contains('không khớp') || t.contains('sai lệch')) {
      return PalmErrorKind.handMismatch;
    }
    if (t.contains('bàn tay') &&
        (t.contains('không nhận') ||
            t.contains('không phát hiện') ||
            t.contains('không tìm thấy'))) {
      return PalmErrorKind.noHand;
    }
    if (t.contains('15mb') || t.contains('dung lượng')) {
      return PalmErrorKind.fileTooLarge;
    }
    if (t.contains('định dạng')) return PalmErrorKind.unsupportedFormat;
    if (t.contains('không đủ xu') || t.contains('số dư')) {
      return PalmErrorKind.insufficientCoins;
    }
    return null;
  }

  static String _detailText(Object? detail) =>
      detail is String ? detail.trim() : '';

  /// Header `Retry-After` (giây); không có thì mặc định chờ 60 giây.
  static Duration _retryAfter(Response<Object?>? response) {
    final raw = response?.headers.value('retry-after');
    final seconds = int.tryParse(raw ?? '');
    return Duration(seconds: (seconds == null || seconds <= 0) ? 60 : seconds);
  }
}
