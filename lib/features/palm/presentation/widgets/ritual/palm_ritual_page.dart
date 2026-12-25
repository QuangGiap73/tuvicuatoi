import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_ritual_scaffold.dart';
import '../../../../ai_chat/presentation/state/ai_chat_launcher_suppression.dart';

/// Khung các màn "Phòng Nghi Lễ" của Chỉ Tay: nền tối, và ẩn nút AI nổi để
/// nó không đè lên nút ở đáy màn.
class PalmRitualPage extends ConsumerStatefulWidget {
  const PalmRitualPage({
    required this.title,
    required this.body,
    this.onBack,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget body;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  ConsumerState<PalmRitualPage> createState() => _PalmRitualPageState();
}

class _PalmRitualPageState extends ConsumerState<PalmRitualPage> {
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
  Widget build(BuildContext context) => HeritageRitualScaffold(
    title: widget.title,
    onBack: widget.onBack,
    trailing: widget.trailing,
    body: widget.body,
  );
}
