import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../providers/pt_entitlement_provider.dart';
import 'pt_advice_view.dart';
import 'pt_advisor_context.dart';
import 'pt_advisor_form.dart';
import 'pt_advisor_pricing.dart';
import 'pt_advisor_submit.dart';

/// Phần 5 — Tư Vấn Nhà Ở: xem thông tin gửi kèm, biểu phí, đặt câu hỏi rồi
/// nhận bài tư vấn AI (tốn Xu, cần đăng nhập).
class PtPartAdvisor extends ConsumerStatefulWidget {
  const PtPartAdvisor({
    required this.onLakinh,
    required this.onRooms,
    required this.onIssues,
    super.key,
  });

  /// Sang phần La Kinh / Đo từng phòng / 12 Lỗi.
  final VoidCallback onLakinh;
  final VoidCallback onRooms;
  final VoidCallback onIssues;

  @override
  ConsumerState<PtPartAdvisor> createState() => _PtPartAdvisorState();
}

class _PtPartAdvisorState extends ConsumerState<PtPartAdvisor> {
  @override
  void initState() {
    super.initState();
    // Số dư có thể đã đổi ở nơi khác (web, tính năng khác): đọc lại khi mở
    // phần. Lần đầu thì provider đang tự tải rồi.
    if (!ref.read(ptEntitlementProvider).loading) {
      Future.microtask(() {
        if (mounted) ref.read(ptEntitlementProvider.notifier).refresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Gợi Ý Bài Trí Không Gian Sống Theo Kiến Trúc Đời Thường',
        style: HeritageText.serif(
          size: 16,
          color: HeritageColors.crimson,
          height: 1.3,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Chuyển toàn bộ thông số la bàn, ánh sáng, gió và thói quen sinh hoạt '
        'thành hướng dẫn ấm áp, dễ tự sắp xếp ngay tại nhà.',
        style: HeritageText.sans(
          size: 12,
          color: HeritageColors.inkMuted,
          height: 1.45,
        ),
      ),
      const SizedBox(height: 12),
      PtAdvisorContext(
        onLakinh: widget.onLakinh,
        onRooms: widget.onRooms,
        onIssues: widget.onIssues,
      ),
      const SizedBox(height: 10),
      const PtAdvisorPricing(),
      const SizedBox(height: 12),
      const PtAdvisorFormFields(),
      const SizedBox(height: 14),
      const PtAdvisorSubmit(),
      const RepaintBoundary(child: PtAdviceView()),
    ],
  );
}
