import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../wallet/presentation/providers/top_up_providers.dart';
import '../../domain/ai_quota.dart';
import '../controllers/ai_chat_controller.dart';

/// Hạn mức hỏi AI của tài khoản hiện tại. `AiQuota` có `==` nên chỉ dựng lại
/// khi lượt còn lại/hạn mức thực sự đổi, không phải mỗi lần hồ sơ làm mới.
final aiQuotaProvider = Provider<AiQuota>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (state) => AiQuota.fromUser(state.asData?.value?.user),
    ),
  ),
);

/// Xu mỗi câu hỏi khi hết lượt miễn phí (bảng giá máy chủ, mặc định 100).
final aiQuestionCostProvider = Provider<int>(
  (ref) =>
      ref.watch(featureCostsProvider).value?.costOf('ai_chat', fallback: 100) ??
      100,
);

/// Chat có thể nhận câu hỏi: đã tải xong chi tiết lá số và không bận.
final aiChatCanSendProvider = Provider<bool>(
  (ref) => ref.watch(
    aiChatControllerProvider.select(
      (state) => state.selectedChartDetail != null && !state.isBusy,
    ),
  ),
);

/// Đã có lá số để hỏi. Ô nhập chỉ cần điều này (không cần rảnh): người dùng
/// vẫn gõ được câu tiếp theo trong lúc AI đang trả lời, và bàn phím không bị
/// đóng mỗi lần gửi.
final aiChatHasChartProvider = Provider<bool>(
  (ref) => ref.watch(
    aiChatControllerProvider.select(
      (state) => state.selectedChartDetail != null,
    ),
  ),
);
