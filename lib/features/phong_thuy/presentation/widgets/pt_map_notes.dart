import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../domain/pt_analysis.dart';

/// Khối "Thông số học thuật & Thần sát năm" (chỉ Chuyên sâu), chữ theo web.
class PtMapScholarPanel extends StatelessWidget {
  const PtMapScholarPanel({required this.analysis, super.key});

  final PtAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final hk = analysis.huyenKhong;
    final year = analysis.luuNien;
    final owner = analysis.cungPhi;
    final shan = hk.shanEntry;
    final xiang = hk.xiangEntry;
    final lines = [
      if (shan != null)
        'Sơn bàn: Sao ${shan.centerStar} nhập trung · ${shan.directionLabel}',
      if (xiang != null)
        'Hướng bàn: Sao ${xiang.centerStar} nhập trung · ${xiang.directionLabel}',
      'Thái Tuế: ${year.thaiTue.direction} (sơn ${year.thaiTue.mountain}) · Tuế Phá: ${year.tuePha.direction}',
      'Tam Sát: ${year.tamSat.direction} (${year.tamSat.mountains.join(', ')}) · Ngũ Hoàng: ${year.nguHoangPalace}',
    ];
    final patterns = hk.patternDescriptions;
    return PtMapNoteBox(
      title:
          'Thông Số Học Thuật & Thần Sát Năm ${year.solarYear} (${year.canChiYear})',
      children: [
        for (final line in lines) _bullet(line),
        if (patterns.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Cách cục nhận diện: ',
                  style: HeritageText.sans(size: 11.5, weight: 700),
                ),
                TextSpan(
                  text: patterns.join(' | '),
                  style: HeritageText.sans(size: 11.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
        if (owner != null) ...[
          const SizedBox(height: 6),
          Text(
            'Mốc Lập Xuân năm sinh: ${owner.lapXuanVn} · Năm xem Lưu Niên: Lập Xuân ${year.lapXuanVn}',
            style: HeritageText.sans(
              size: 10.5,
              color: HeritageColors.inkMuted,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  static Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text('• $text', style: HeritageText.sans(size: 11.5, height: 1.45)),
  );
}

/// Danh sách gợi ý phối hợp không gian ("• …").
class PtMapAdviceCard extends StatelessWidget {
  const PtMapAdviceCard({required this.title, required this.items, super.key});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => PtMapNoteBox(
    title: title,
    children: [
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '• $item',
            style: HeritageText.sans(size: 11.5, height: 1.5),
          ),
        ),
    ],
  );
}

/// Khung ghi chú nền giấy: tiêu đề đỏ son + nội dung.
class PtMapNoteBox extends StatelessWidget {
  const PtMapNoteBox({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFAF2E0),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: HeritageColors.gold.withValues(alpha: .7)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: HeritageText.sans(
            size: 11.5,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
        const SizedBox(height: 6),
        ...children,
      ],
    ),
  );
}
