import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/v1_session.dart';
import '../controllers/auth_controller.dart';

/// Một phiên `/v1` cho mỗi tài khoản: tạo lại khi đổi người dùng để JWT của
/// người trước không bị dùng nhầm. Hỗ trợ, chỉ tay, ví Xu... dùng chung.
final v1SessionProvider = Provider<V1Session>((ref) {
  ref.watch(
    authControllerProvider.select((state) => state.asData?.value?.user.id),
  );
  return V1Session(ref.watch(dioProvider));
});
