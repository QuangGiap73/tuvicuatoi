import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../providers/kd_cast_provider.dart';
import '../../state/kd_cast_state.dart';
import 'cast/kd_coin_panel.dart';
import 'cast/kd_line_board.dart';
import 'cast/kd_maihoa_panel.dart';
import 'cast/kd_method_pills.dart';
import 'cast/kd_question_card.dart';
import 'cast/kd_yarrow_panel.dart';

/// Tab "Gieo Quẻ" — Phòng Gieo Quẻ (KD-01): 3 Đồng Xu, Mai Hoa, Cỏ Thi.
class KdCastTab extends ConsumerWidget {
  const KdCastTab({super.key});

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final cast = ref.read(kdCastProvider.notifier);
    final ok = await cast.submit();
    if (!ok || !context.mounted) return;
    await context.push(AppRoute.kinhDichResult);
    // Xem xong quay lại: bắt đầu một lần gieo mới, câu hỏi cũ được xóa.
    if (context.mounted) cast.reset(keepQuestion: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(kdCastProvider.select((s) => s.mode));
    void submit() => _submit(context, ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const KdQuestionCard(),
        const SizedBox(height: 12),
        const KdMethodPills(),
        const SizedBox(height: 12),
        switch (mode) {
          KdCastMode.coins => KdCoinPanel(onSubmit: submit),
          KdCastMode.yarrow => KdYarrowPanel(onSubmit: submit),
          KdCastMode.maiHoa => KdMaiHoaPanel(onSubmit: submit),
        },
        // Mai Hoa do máy chủ lập cả quẻ nên không có bảng hào gieo tay.
        if (mode.isLineByLine) ...[
          const SizedBox(height: 12),
          const KdLineBoard(),
        ],
      ],
    );
  }
}
