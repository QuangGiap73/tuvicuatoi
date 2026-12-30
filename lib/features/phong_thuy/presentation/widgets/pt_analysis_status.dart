import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_spinner.dart';
import '../../state/pt_analysis_state.dart';
import '../../state/pt_hub_state.dart';
import '../providers/pt_analysis_provider.dart';

/// Dòng trạng thái lập tinh bàn dưới form: đang tính, kết quả tóm tắt
/// ("Vận 8 · Hạ Quái · Khảm trạch") hoặc lỗi kèm nút Thử lại. Lỗi mạng không
/// chặn la bàn: kéo và nhập vẫn dùng được, chỉ chưa có điểm.
class PtAnalysisStatusLine extends ConsumerWidget {
  const PtAnalysisStatusLine({required this.mode, super.key});

  final PtViewMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ptAnalysisProvider);
    final analysis = state.analysis;
    final researcher = mode == PtViewMode.researcher;

    if (state.hasError) {
      return Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: _box(HeritageColors.crimson),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.error?.message ?? 'Chưa lập được tinh bàn.',
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.crimson,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'La bàn vẫn dùng được; chỉ phần điểm số cần kết nối mạng.',
                style: HeritageText.sans(
                  size: 11,
                  color: HeritageColors.inkMuted,
                ),
              ),
              if (state.error?.canRetry ?? true) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: ref.read(ptAnalysisProvider.notifier).retry,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Thử lại',
                      style: HeritageText.sans(
                        size: 13,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final hk = analysis?.huyenKhong;
    final summary = hk == null
        ? null
        : [
            'Vận ${hk.van}',
            if (hk.mode.label.isNotEmpty) hk.mode.label,
            if (researcher && hk.trachQuai.isNotEmpty) hk.trachQuai,
          ].join(' · ');

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _box(HeritageColors.gold),
        child: Row(
          children: [
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: HeritageSpinner(size: 18),
              ),
            Expanded(
              child: Text(
                state.isLoading
                    ? 'Đang lập tinh bàn…'
                    : summary ?? 'Chưa có kết quả',
                style: HeritageText.sans(
                  size: 13,
                  weight: 600,
                  color: HeritageColors.inkLabel,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static BoxDecoration _box(Color border) => BoxDecoration(
    color: HeritageColors.silkIvory,
    border: Border.all(color: border),
    borderRadius: BorderRadius.circular(12),
  );
}

/// Điểm hài hòa và hậu tố hướng cho chip ở đầu trang; null khi chưa có kết quả.
(int, String)? ptScoreChipData(PtAnalysisState state, PtViewMode mode) {
  final a = state.analysis;
  if (a == null || state.hasError) return null;
  final facing = a.huyenKhong.compass.facing;
  return (
    a.scores.total,
    mode == PtViewMode.researcher ? facing.name : facing.direction,
  );
}
