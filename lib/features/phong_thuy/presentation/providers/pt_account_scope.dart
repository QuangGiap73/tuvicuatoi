import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';

/// Số đo, hồ sơ nhà và bài tư vấn của Phong Thủy được giữ trong suốt phiên mở
/// app (đi đăng nhập, nạp Xu hay rời trang rồi quay lại vẫn còn). Con số này
/// đổi khi một tài khoản **đăng xuất hoặc đổi sang tài khoản khác** để bỏ hết
/// dữ liệu của người trước; khách vừa đăng nhập thì giữ nguyên.
class PtAccountScope extends Notifier<int> {
  int _serial = 0;

  @override
  int build() {
    ref.listen(authSessionUserIdProvider, (previous, next) {
      if (previous != null && previous != next) state = ++_serial;
    });
    return _serial;
  }
}

final ptAccountScopeProvider = NotifierProvider<PtAccountScope, int>(
  PtAccountScope.new,
);
