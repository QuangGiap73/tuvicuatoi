import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/heritage/heritage_confirm_sheet.dart';
import '../../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../kd_result_actions.dart';
import '../providers/kd_interpret_provider.dart';
import '../providers/kd_result_provider.dart';
import '../providers/kd_save_provider.dart';
import '../widgets/kd_notice_card.dart';
import '../widgets/result/kd_result_bar.dart';
import '../widgets/result/kd_result_body.dart';
import '../widgets/result/kd_share_button.dart';

/// Lá quẻ & luận giải (KD-02): đầu thẻ cùng ba tab Lời quẻ · Lục Hào ·
/// Luận giải (AI, có phí), lưu Sổ Quẻ.
class KdResultPage extends ConsumerStatefulWidget {
  const KdResultPage({super.key});

  @override
  ConsumerState<KdResultPage> createState() => _KdResultPageState();
}

class _KdResultPageState extends ConsumerState<KdResultPage> {
  /// Đã được phép rời (người dùng đã xác nhận).
  bool _leaving = false;

  bool get _running => ref.read(kdInterpretProvider).running;

  /// Có bài luận giải (đã trả phí) mà chưa vào Sổ Quẻ.
  bool get _hasUnsavedReading {
    if (ref.read(authSessionUserIdProvider) == null) return false;
    final interpret = ref.read(kdInterpretProvider);
    if (!interpret.hasText) return false;
    // Bài luận mở từ sổ đã có sẵn thì đã được lưu.
    return ref
        .read(kdSaveProvider)
        .hasUnsaved(hasInterpretation: interpret.hasText);
  }

  void _exit() {
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.canPop() ? context.pop() : context.go(AppRoute.kinhDich);
    });
  }

  Future<void> _tryLeave() async {
    if (_running) {
      showHeritageSnack(context, 'Đang luận giải, vui lòng chờ một chút.');
      return;
    }
    if (!_hasUnsavedReading) {
      _exit();
      return;
    }
    final choice = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HeritageConfirmSheet(
        eyebrow: 'SỔ QUẺ',
        title: 'Bài luận giải chưa được lưu',
        message:
            'Bạn đã trả phí cho bài luận giải này. Hãy lưu vào Sổ Quẻ để xem '
            'lại bất cứ lúc nào.',
        confirmLabel: 'Lưu & thoát',
        cancelLabel: 'Thoát, không lưu',
      ),
    );
    if (!mounted || choice == null) return; // chạm ra ngoài: ở lại
    if (choice) {
      final ok = await KdResultActions.save(context, ref);
      if (!mounted || !ok) return; // lưu lỗi: ở lại để thử lại
    }
    _exit();
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(kdResultProvider);
    // Theo dõi để PopScope cập nhật khi trạng thái chặn thay đổi.
    ref.watch(kdInterpretProvider);
    ref.watch(kdSaveProvider);
    final guard = !_leaving && (_running || _hasUnsavedReading);
    return PopScope(
      canPop: !guard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tryLeave();
      },
      child: HeritageScaffold(
        title: 'Lá Quẻ & Luận Giải',
        onBack: _tryLeave,
        trailingReserve: 56,
        trailing: result == null ? null : const KdShareButton(),
        bottomBar: result == null ? null : KdResultBar(onNewCast: _tryLeave),
        body: result == null ? _Empty(onBack: _tryLeave) : const KdResultBody(),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => HeritageScrollBody(
    child: KdNoticeCard(
      title: 'Chưa có lá quẻ',
      message: 'Hãy gieo một quẻ để xem lá quẻ ở đây.',
      actionLabel: 'Gieo quẻ',
      onAction: onBack,
    ),
  );
}
