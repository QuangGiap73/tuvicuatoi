import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../state/pt_hub_state.dart';
import '../../state/pt_profile_state.dart';
import '../providers/pt_analysis_provider.dart';
import 'pt_house_sheet.dart';
import 'pt_toggles.dart';

/// Hồ sơ ngôi nhà ở phần La Kinh: một thẻ tóm tắt ("15/01/1995, Nam · Xây 2021,
/// xem cho năm 2026 · Sửa"). Bấm thẻ mở bảng "Thông tin nhà" để nhập ngày sinh,
/// giới tính, năm xây và năm muốn xem. Chuyên sâu thêm chế độ tinh bàn.
class PtHouseForm extends ConsumerWidget {
  const PtHouseForm({required this.mode, required this.onSaved, super.key});

  final PtViewMode mode;

  /// Gọi sau khi lưu bảng "Thông tin nhà" (đi tới Bản Đồ 9 Góc).
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(ptProfileProvider);
    final controller = ref.read(ptProfileProvider.notifier);
    final researcher = mode == PtViewMode.researcher;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(
          profile: profile,
          onTap: () => showPtHouseSheet(context, ref, onSaved: onSaved),
        ),
        if (researcher) ...[
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'CHẾ ĐỘ TINH BÀN',
              style: HeritageText.sans(
                size: 11,
                weight: 700,
                color: HeritageColors.inkLabel,
                letterSpacing: .3,
              ),
            ),
          ),
          PtSegmented<PtChartChoice>(
            options: PtChartChoice.values,
            selected: profile.chart,
            labelOf: (c) => c.label,
            onSelect: controller.setChart,
            semanticLabel: 'Chế độ tinh bàn',
            selectedColor: HeritageColors.inkLabel,
          ),
        ],
      ],
    );
  }
}

/// Thẻ tóm tắt. Chưa có gia chủ thì mời nhập; có rồi thì hiện "ngày sinh, giới
/// tính" và "Xây …, xem cho năm …".
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.profile, required this.onTap});

  final PtHouseProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final who = profile.hasOwner
        ? '${profile.birth!.display}, ${profile.gender!.label}'
        : 'Nhập ngày sinh để xem hướng hợp tuổi';
    final house = 'Xây ${profile.buildYear}, xem cho năm ${profile.annualYear}';
    final action = profile.hasOwner ? 'Sửa' : 'Nhập';
    return Semantics(
      button: true,
      label: 'Thông tin nhà: $who. $house. Bấm để ${action.toLowerCase()}.',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          decoration: BoxDecoration(
            color: HeritageColors.silkIvory,
            border: Border.all(color: HeritageColors.gold),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      who,
                      style: HeritageText.sans(
                        size: 14,
                        weight: profile.hasOwner ? 700 : 600,
                        color: profile.hasOwner
                            ? HeritageColors.ink
                            : HeritageColors.inkLabel,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      house,
                      style: HeritageText.sans(
                        size: 12,
                        color: HeritageColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                child: Text(
                  action,
                  style: HeritageText.sans(
                    size: 13,
                    weight: 700,
                    color: HeritageColors.crimson,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
