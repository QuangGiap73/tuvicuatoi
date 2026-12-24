import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/widgets/heritage/heritage_icon.dart';
import '../../domain/daily_fortune.dart';
import '../../domain/daily_view.dart';

/// Lưới 2 cột 4 thẻ Công việc / Tài lộc / Tình cảm / Sức khỏe, xen kẽ nền
/// lụa ngà và gỗ gụ như thiết kế. Thẻ không có nội dung bị bỏ.
class DailyAspectGrid extends StatelessWidget {
  const DailyAspectGrid({required this.fortune, super.key});

  final DailyFortune fortune;

  @override
  Widget build(BuildContext context) {
    final items = aspectsOf(fortune.personal!);
    if (items.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AspectCard(aspect: left.$1, text: left.$2),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _AspectCard(aspect: right.$1, text: right.$2),
              ),
            ],
          ),
        ),
      );
    }
    return RepaintBoundary(child: Column(children: rows));
  }
}

class _AspectCard extends StatelessWidget {
  const _AspectCard({required this.aspect, required this.text});

  final DailyAspect aspect;
  final String text;

  static const _icons = {
    DailyAspect.career: HeritageIcons.pillarTuvi,
    DailyAspect.wealth: HeritageIcons.coin,
    DailyAspect.love: HeritageIcons.lotusSmall,
    DailyAspect.health: HeritageIcons.sun,
  };

  @override
  Widget build(BuildContext context) {
    final dark = aspect.dark;
    final titleColor = dark ? const Color(0xFFF6D98B) : HeritageColors.crimson;
    return HeritageFrame(
      style: dark
          ? HeritageFrameStyle.cardDarkCompact
          : HeritageFrameStyle.cardCompact,
      padding: const EdgeInsets.fromLTRB(19, 18, 17, 18),
      onTap: () => _showFull(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              HeritageIcon(_icons[aspect]!, size: 12, color: titleColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  aspect.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HeritageText.serif(size: 12, color: titleColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: HeritageText.sans(
              size: 10.5,
              weight: 400,
              color: dark ? const Color(0xFFF0E2CB) : HeritageColors.inkLabel,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showFull(BuildContext context) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      backgroundColor: HeritageColors.silkIvory,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HeritageColors.gold),
      ),
      title: Text(
        aspect.title,
        style: HeritageText.serif(size: 16, color: HeritageColors.crimson),
      ),
      content: SingleChildScrollView(
        child: Text(
          text,
          style: HeritageText.sans(
            size: 13,
            weight: 400,
            color: HeritageColors.inkLabel,
            height: 1.5,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: Text(
            'Đóng',
            style: HeritageText.sans(
              size: 12,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Thẻ "Tứ Hóa & Phương Vị": Tứ Hóa của ngày, màu hợp, hướng và tương tác
/// địa chi/ngũ hành giữa lá số với ngày.
class DailyPersonalDetails extends StatelessWidget {
  const DailyPersonalDetails({required this.fortune, super.key});

  final DailyFortune fortune;

  @override
  Widget build(BuildContext context) {
    final personal = fortune.personal!;
    final mutagens = mutagensOf(personal);
    final summary = fortune.summary.trim();
    final hasLucky =
        personal.luckyColor.trim().isNotEmpty ||
        personal.luckyDirection.trim().isNotEmpty;
    if (mutagens.isEmpty && !hasLucky && summary.isEmpty) {
      return const SizedBox.shrink();
    }
    return RepaintBoundary(
      child: HeritageFrame(
        fillWidth: true,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tứ Hóa & Phương Vị',
              style: HeritageText.serif(
                size: 13,
                color: HeritageColors.crimson,
              ),
            ),
            if (mutagens.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (label, star) in mutagens)
                    _Chip(
                      '$label · ${star.star}'
                      '${star.palace.isEmpty ? '' : ' (${star.palace})'}',
                    ),
                ],
              ),
            ],
            if (hasLucky) ...[
              const SizedBox(height: 10),
              if (personal.luckyColor.trim().isNotEmpty)
                _Fact(
                  'Màu hợp',
                  personal.luckyColor,
                  personal.luckyColorReason,
                ),
              if (personal.luckyDirection.trim().isNotEmpty)
                _Fact('Hướng xuất hành', personal.luckyDirection, ''),
            ],
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                summary,
                style: HeritageText.sans(
                  size: 11,
                  weight: 400,
                  color: HeritageColors.inkLabel,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFF3E1B8),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 10,
        weight: 700,
        color: HeritageColors.crimson,
      ),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, this.note);
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text.rich(
      TextSpan(
        style: HeritageText.sans(
          size: 11,
          weight: 400,
          color: HeritageColors.inkLabel,
          height: 1.45,
        ),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: value),
          if (note.trim().isNotEmpty) TextSpan(text: ' — ${note.trim()}'),
        ],
      ),
    ),
  );
}
