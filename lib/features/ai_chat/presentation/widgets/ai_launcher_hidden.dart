import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/ai_chat_launcher_suppression.dart';

/// Ẩn nút AI nổi suốt thời gian [child] còn trên màn hình, để nó không đè lên
/// nút ở đáy các màn "Phòng Nghi Lễ".
class AiLauncherHidden extends ConsumerStatefulWidget {
  const AiLauncherHidden({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AiLauncherHidden> createState() => _AiLauncherHiddenState();
}

class _AiLauncherHiddenState extends ConsumerState<AiLauncherHidden> {
  late final AiChatLauncherSuppression _suppression;

  @override
  void initState() {
    super.initState();
    _suppression = ref.read(aiChatLauncherSuppressionProvider.notifier);
    // Đổi state trong initState bị cấm: đợi khung đầu tiên.
    Future.microtask(() {
      if (mounted) _suppression.acquire();
    });
  }

  @override
  void dispose() {
    // Riverpod cấm đổi state ngay trong dispose: hoãn sang cuối khung hình.
    Future.microtask(() {
      try {
        _suppression.release();
      } on Object {
        // Cả ứng dụng đã đóng (container huỷ trước): không còn gì để trả.
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
