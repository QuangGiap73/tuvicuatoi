import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_analysis.dart';
import '../../domain/pt_format.dart';
import '../../domain/pt_map_texts.dart';

/// Hai ô tóm tắt trên bản đồ: "4 hướng hợp tuổi" · "Hướng ngôi nhà" (Phổ
/// thông) hoặc "Gia chủ & Mệnh lý" · "Vận · Tọa / Hướng" (Chuyên sâu). Chưa
/// nhập ngày sinh thì chạm ô trái để mở bảng nhập.
class PtMapSummary extends StatelessWidget {
  const PtMapSummary({
    required this.analysis,
    required this.buildYear,
    required this.researcher,
    required this.onEnterBirth,
    super.key,
  });

  final PtAnalysis analysis;
  final int buildYear;
  final bool researcher;
  final VoidCallback onEnterBirth;

  static String _keep(String text) => text.replaceAll(' ', '\u00A0');

  @override
  Widget build(BuildContext context) {
    final hk = analysis.huyenKhong;
    final compass = hk.compass;
    final owner = analysis.cungPhi;
    final deg = ptFormatDeg(compass.normalizedDeg);
    final missing = owner == null;

    final left = researcher
        ? _SummaryCell(
            title: 'Gia chủ & Mệnh lý',
            value: owner == null
                ? 'Chưa nhập'
                : '${owner.cungPhiName} (${owner.cungPhiElement})',
            detail: owner == null
                ? 'Chạm để nhập ngày sinh'
                : [
                    ptGroupLabel(owner.group),
                    owner.canChiYear,
                    if (owner.lapXuanCutApplied) 'Trước Lập Xuân',
                  ].join(' · '),
            onTap: missing ? onEnterBirth : null,
          )
        : _SummaryCell(
            title: '4 hướng hợp tuổi bạn',
            value: owner == null
                ? 'Chưa nhập ngày sinh'
                // Khoảng trắng cứng: không ngắt đôi "Đông Bắc".
                : owner.goodDirections
                      .map((d) => _keep(d.direction))
                      .join(' · '),
            detail: missing
                ? 'Chạm để nhập ngày sinh'
                : 'Nên quay đầu giường & bàn làm việc',
            onTap: missing ? onEnterBirth : null,
          );

    final right = researcher
        ? _SummaryCell(
            title: [
              'Vận ${hk.van}',
              if (hk.mode.label.isNotEmpty) hk.mode.label,
            ].join(' · '),
            value: 'Tọa ${compass.sitting.name} · Hướng ${compass.facing.name}',
            detail: 'Mặt tiền ${compass.facing.direction} ($deg°)',
          )
        : _SummaryCell(
            title: 'Hướng ngôi nhà',
            value: 'Mặt tiền: ${compass.facing.direction} ($deg°)',
            detail:
                'Lưng nhà: ${compass.sitting.direction} · ${_keep('Xây năm $buildYear')}',
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFAF2E0),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: HeritageColors.gold.withValues(alpha: .6),
          ),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: left),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: HeritageColors.gold.withValues(alpha: .6),
            ),
            Expanded(child: right),
          ],
        ),
      ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.title,
    required this.value,
    required this.detail,
    this.onTap,
  });

  final String title;
  final String value;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: HeritageText.sans(
                size: 9,
                weight: 700,
                color: HeritageColors.bronze,
                letterSpacing: .4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: HeritageText.sans(size: 11.5, weight: 700, height: 1.35),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: HeritageText.sans(
                size: 10,
                color: onTap == null
                    ? HeritageColors.inkMuted
                    : HeritageColors.crimson,
                weight: onTap == null ? 400 : 700,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
