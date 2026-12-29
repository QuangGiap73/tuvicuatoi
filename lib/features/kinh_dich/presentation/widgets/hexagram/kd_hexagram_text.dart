import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/kd_hexagram.dart';
import '../../../domain/kd_hexagram_detail.dart';
import '../../providers/kd_hexagram_sim_provider.dart';
import '../result/kd_section_label.dart';

/// Tab "Kinh Văn", chia thành các khối rời để trang dựng lười từng khối và mỗi
/// khối có lớp vẽ riêng (bật / tắt hào động chỉ vẽ lại khối liên quan).
List<Widget> kdHexagramTextBlocks(KdHexagramDetail detail) => [
  if (detail.guaci.isNotEmpty || detail.overview.isNotEmpty)
    _Card(
      label: 'QUÁI TỪ · KINH VĂN',
      children: [
        if (detail.guaci.isNotEmpty)
          _Quote(detail.guaci, detail.guaciTranslation),
        if (detail.overview.isNotEmpty) _Body(detail.overview),
      ],
    ),
  KdFocusYaoCard(detail: detail),
  if (detail.tuanci.isNotEmpty || detail.daxiang.isNotEmpty)
    _Card(
      label: 'THOÁN TRUYỆN & ĐẠI TƯỢNG',
      children: [
        if (detail.tuanci.isNotEmpty) _Body(detail.tuanci),
        if (detail.daxiang.isNotEmpty) _Body(detail.daxiang),
      ],
    ),
  if (detail.lines.isNotEmpty) KdSixYaoCard(detail: detail),
];

/// Hào từ của các hào đang bật động; ẩn khi chưa bật hào nào.
class KdFocusYaoCard extends ConsumerWidget {
  const KdFocusYaoCard({required this.detail, super.key});

  final KdHexagramDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moving = ref.watch(kdHexagramSimProvider(detail.hexagram.id));
    final focus = [
      for (final l in detail.lines)
        if (moving.contains(l.position)) l,
    ];
    if (focus.isEmpty) return const SizedBox.shrink();
    return _Card(
      label: focus.length == 1
          ? 'HÀO TỪ TIÊU ĐIỂM (HÀO ${focus.single.position})'
          : 'HÀO TỪ CÁC HÀO ĐỘNG',
      children: [for (final l in focus) _YaoBlock(yao: l, moving: true)],
    );
  }
}

/// Đủ sáu hào từ (hào động tô đỏ) và Dụng Cửu / Dụng Lục nếu có.
class KdSixYaoCard extends ConsumerWidget {
  const KdSixYaoCard({required this.detail, super.key});

  final KdHexagramDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moving = ref.watch(kdHexagramSimProvider(detail.hexagram.id));
    return _Card(
      label: 'SÁU HÀO TỪ',
      children: [
        for (final l in detail.lines.reversed)
          _YaoBlock(yao: l, moving: moving.contains(l.position)),
        if (detail.yong != null) _YaoBlock(yao: detail.yong!, moving: false),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: HeritageFrame(
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KdSectionLabel(label),
          for (final c in children) ...[const SizedBox(height: 10), c],
        ],
      ),
    ),
  );
}

class _Quote extends StatelessWidget {
  const _Quote(this.text, this.translation);

  final String text;
  final String translation;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '“$text”',
        style: HeritageText.serif(size: 15.5, weight: 700, height: 1.45),
      ),
      if (translation.isNotEmpty) ...[
        const SizedBox(height: 6),
        _Body(translation),
      ],
    ],
  );
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: HeritageText.sans(
      size: 13,
      color: HeritageColors.inkLabel,
      height: 1.6,
    ),
  );
}

class _YaoBlock extends StatelessWidget {
  const _YaoBlock({required this.yao, required this.moving});

  final KdYao yao;
  final bool moving;

  @override
  Widget build(BuildContext context) {
    final title = yao.position == 0
        ? yao.label
        : '${yao.label} · Hào ${yao.position}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            moving ? '$title · đang động' : title,
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: moving ? HeritageColors.crimson : HeritageColors.bronze,
            ),
          ),
          const SizedBox(height: 3),
          Text(yao.yaoci, style: HeritageText.serif(size: 13.5, height: 1.5)),
          if (yao.translation.isNotEmpty) ...[
            const SizedBox(height: 3),
            _Body(yao.translation),
          ],
        ],
      ),
    );
  }
}
