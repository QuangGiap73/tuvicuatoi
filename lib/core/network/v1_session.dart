import 'package:dio/dio.dart';

/// Phiên gọi các API `/v1/*` (hỗ trợ, chỉ tay, ví Xu...).
///
/// `/v1` chỉ nhận JWT (`access_token`, sống 30 phút), không nhận session token
/// như `/auth/*`, nên đổi session lấy JWT qua `POST /auth/refresh/` và giữ lại
/// trong bộ nhớ ~25 phút để mỗi lần gọi không tốn thêm một request. Nhiều
/// tính năng dùng chung một phiên để không đổi JWT lặp lại.
class V1Session {
  V1Session(this._dio, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _now;

  String? _jwt;
  DateTime _jwtExpiry = DateTime.fromMillisecondsSinceEpoch(0);
  Future<String>? _pending;

  static const _lifetime = Duration(minutes: 25);

  /// Nhiều yêu cầu cùng lúc dùng chung MỘT lần đổi JWT.
  Future<String> token({bool force = false}) {
    if (!force && _jwt != null && _now().isBefore(_jwtExpiry)) {
      return Future.value(_jwt);
    }
    return _pending ??= _exchange().whenComplete(() => _pending = null);
  }

  Future<String> _exchange() async {
    final response = await _dio.post<Object?>('/auth/refresh/');
    final body = response.data;
    final jwt = body is Map ? body['access_token']?.toString() : null;
    if (jwt == null || jwt.isEmpty) {
      throw const SessionExpiredException(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }
    _jwt = jwt;
    _jwtExpiry = _now().add(_lifetime);
    return jwt;
  }

  /// Chạy [call] kèm JWT; gặp 401 thì đổi JWT mới và thử lại đúng một lần.
  Future<T> run<T>(Future<T> Function(String jwt) call) async {
    for (var attempt = 0; ; attempt++) {
      final jwt = await token(force: attempt > 0);
      try {
        return await call(jwt);
      } on DioException catch (error) {
        if (error.response?.statusCode == 401 && attempt == 0) continue;
        rethrow;
      }
    }
  }
}

/// Không đổi được session lấy JWT: cần đăng nhập lại.
class SessionExpiredException implements Exception {
  const SessionExpiredException(this.message);

  final String message;

  @override
  String toString() => message;
}
