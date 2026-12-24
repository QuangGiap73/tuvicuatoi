import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

abstract interface class NotificationRepository {
  /// Số thông báo chưa đọc; `0` khi chưa đăng nhập.
  Future<int> unreadCount({CancelToken? cancelToken});
}

class ApiNotificationRepository implements NotificationRepository {
  const ApiNotificationRepository(this._dio);
  final Dio _dio;

  @override
  Future<int> unreadCount({CancelToken? cancelToken}) async {
    final response = await _dio.get<Object?>(
      '/monetization/notifications/',
      queryParameters: const {'limit': 1},
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data is! Map) return 0;
    final raw = data['unread_count'];
    return raw is num ? raw.toInt().clamp(0, 999999) : 0;
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => ApiNotificationRepository(ref.watch(dioProvider)),
);

/// Số thông báo chưa đọc. Khách = 0; lỗi mạng cũng = 0 (chấm đỏ chỉ là gợi ý,
/// không đáng để báo lỗi trên Trang chủ).
final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final userId = ref.watch(authSessionUserIdProvider);
  if (userId == null) return 0;
  final token = CancelToken();
  ref.onDispose(token.cancel);
  try {
    return await ref
        .read(notificationRepositoryProvider)
        .unreadCount(cancelToken: token);
  } on DioException {
    return 0;
  }
});
