import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/kd_cast.dart';
import '../../../domain/kd_passage.dart';
import 'kd_section_label.dart';

/// Tab "Chu Hy": cách đọc theo số hào động và các đoạn kinh văn được chỉ
/// định (phần chính trước, phần tham khảo sau), rồi Đại Tượng của quẻ Bản.
class KdChuHyView extends StatelessWidget {
  const KdChuHyView({required this.cast, super.key});

  final KdCast cast;

  @override
  Widget build(BuildContext context) {
    final passages = kdChuHyPassages(cast);
    final daxiang = cast.content.ben?.daxiang ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cast.chuHy.ruleSummary.isNotEmpty)
          _Card(
            children: [
              const KdSectionLabel('CÁCH ĐỌC (CHU HY)'),
              const SizedBox(height: 6),
              _Body(cast.chuHy.ruleSummary),
            ],
          ),
        for (final p in passages) ...[
          const SizedBox(height: 12),
          _PassageCard(passage: p),
        ],
        if (daxiang.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Card(
            children: [
              const KdSectionLabel('ĐẠI TƯỢNG'),
              const SizedBox(height: 6),
              _Body(daxiang),
            ],
          ),
        ],
      ],
    );
  }
}

class _PassageCard extends StatelessWidget {
  const _PassageCard({required this.passage});

  final KdPassage passage;

  @override
  Widget build(BuildContext context) => _Card(
    children: [
      // Căn theo đường chữ của dòng đầu: tiêu đề dài xuống hai dòng thì nhãn
      // vẫn nằm ngang hàng với dòng đầu, không trôi xuống giữa.
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: KdSectionLabel(passage.title.toUpperCase())),
          const SizedBox(width: 8),
          Text(
            passage.isPrimary ? 'ĐỌC CHÍNH' : 'THAM KHẢO',
            style: HeritageText.sans(
              size: 10.5,
              weight: 700,
              color: passage.isPrimary
                  ? HeritageColors.crimson
                  : HeritageColors.inkMuted,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        passage.text,
        style: HeritageText.serif(size: 15, weight: 600, height: 1.5),
      ),
      if (passage.translation.isNotEmpty) ...[
        const SizedBox(height: 8),
        _Body(passage.translation),
      ],
      if (passage.xiaoxiang.isNotEmpty) ...[
        const SizedBox(height: 10),
        const KdSectionLabel('TIỂU TƯỢNG'),
        const SizedBox(height: 4),
        _Body(passage.xiaoxiang),
      ],
      if (passage.meaning.isNotEmpty) ...[
        const SizedBox(height: 10),
        const KdSectionLabel('ỨNG DỤNG'),
        const SizedBox(height: 4),
        _Body(passage.meaning),
      ],
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    fillWidth: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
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
      height: 1.55,
    ),
  );
}
