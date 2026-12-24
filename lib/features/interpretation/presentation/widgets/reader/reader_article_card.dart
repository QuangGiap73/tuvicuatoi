import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../domain/reading_article.dart';
import '../../state/reader_view.dart';
import 'reader_palette.dart';

/// Thẻ bài đọc trong khung vàng: nhãn nhóm + thời gian đọc, tiêu đề lớn, chip
/// chính tinh, thân bài, hộp lời khuyên. Giai đoạn chưa đọc được (đang tải,
/// đang đồng bộ, khóa, trống) dùng chung khung nhưng thay phần thân.
class ReaderArticleCard extends StatelessWidget {
  const ReaderArticleCard({
    required this.view,
    required this.palette,
    required this.fontSize,
    required this.onUnlock,
    required this.onRetry,
    required this.buyOneGetBoth,
    super.key,
  });

  final ReaderView view;
  final ReaderPalette palette;
  final int fontSize;
  final VoidCallback onUnlock;
  final VoidCallback onRetry;

  /// Mua 1 mục đọc được cả hai bản (theo bảng giá của máy chủ).
  final bool buyOneGetBoth;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: HeritageFrame(
      style: palette.cardFrame,
      fillWidth: true,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Header(view: view, palette: palette),
          const SizedBox(height: 14),
          if (view.article.headline != null) ...[
            Text(
              view.article.headline!,
              style: HeritageText.serif(
                size: 17,
                weight: 700,
                color: palette.headline,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            Text(
              view.section.title,
              style: HeritageText.serif(
                size: 17,
                weight: 700,
                color: palette.headline,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (view.stars.isNotEmpty) ...[
            _StarChips(stars: view.stars, palette: palette),
            const SizedBox(height: 16),
          ],
          switch (view.phase) {
            ReaderPhase.ready => _Body(
              article: view.article,
              palette: palette,
              fontSize: fontSize,
            ),
            ReaderPhase.locked => _Teaser(
              view: view,
              palette: palette,
              fontSize: fontSize,
              onUnlock: onUnlock,
              buyOneGetBoth: buyOneGetBoth,
            ),
            ReaderPhase.loading => _Status(
              palette: palette,
              message: 'Đang tải nội dung luận giải…',
              loading: true,
            ),
            ReaderPhase.syncing => _Status(
              palette: palette,
              message:
                  'Quyền đọc đã được ghi nhận, nội dung đầy đủ đang đồng bộ.',
              loading: true,
              action: 'Tải lại',
              onAction: onRetry,
            ),
            ReaderPhase.empty => _Status(
              palette: palette,
              message: 'Máy chủ chưa có nội dung cho mục này.',
              action: 'Tải lại',
              onAction: onRetry,
            ),
          },
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.view, required this.palette});

  final ReaderView view;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final minutes = view.phase == ReaderPhase.ready
        ? view.article.readMinutes
        : 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.spa_outlined, size: 15, color: palette.eyebrow),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            view.eyebrow,
            style: HeritageText.sans(
              size: 10,
              weight: 700,
              color: palette.eyebrow,
              letterSpacing: 1.2,
            ),
          ),
        ),
        if (minutes > 0) ...[
          const SizedBox(width: 8),
          Text(
            '$minutes phút đọc',
            style: HeritageText.sans(
              size: 10,
              weight: 600,
              color: palette.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _StarChips extends StatelessWidget {
  const _StarChips({required this.stars, required this.palette});

  final List<String> stars;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final star in stars)
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.chipFill,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: palette.chipBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            child: Text(
              star,
              style: HeritageText.sans(
                size: 10,
                weight: 600,
                color: palette.chipText,
              ),
            ),
          ),
        ),
    ],
  );
}

/// Thân bài: một khối chọn-được (`SelectionArea`) thay vì mỗi đoạn một ô nhập,
/// nên cuộn bài dài vẫn nhẹ.
class _Body extends StatelessWidget {
  const _Body({
    required this.article,
    required this.palette,
    required this.fontSize,
  });

  final ReadingArticle article;
  final ReaderPalette palette;
  final int fontSize;

  @override
  Widget build(BuildContext context) {
    final size = fontSize.toDouble();
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < article.blocks.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == article.blocks.length - 1 && article.advice == null
                    ? 0
                    : article.blocks[i].kind == ArticleBlockKind.heading
                    ? 8
                    : 16,
              ),
              child: _Block(
                block: article.blocks[i],
                palette: palette,
                size: size,
              ),
            ),
          if (article.advice != null)
            _AdviceBox(
              advice: article.advice!,
              palette: palette,
              size: size - 2,
            ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.block,
    required this.palette,
    required this.size,
  });

  final ArticleBlock block;
  final ReaderPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (block.kind == ArticleBlockKind.heading) {
      return Text(
        block.text,
        style: HeritageText.serif(
          size: 15,
          weight: 700,
          color: palette.headline,
          height: 1.35,
        ),
      );
    }
    final base = HeritageText.reading(size: size, color: palette.body);
    return Text.rich(_withLabel(block.text, base), style: base);
  }

  /// Nhãn ngắn trước dấu hai chấm ("Điểm mạnh: ...") được in đậm.
  static TextSpan _withLabel(String value, TextStyle base) {
    final colon = value.indexOf(':');
    final firstBreak = value.indexOf('\n');
    final hasLabel =
        colon > 0 &&
        colon <= 48 &&
        (firstBreak < 0 || colon < firstBreak) &&
        !value.substring(0, colon).contains(RegExp(r'[.!?]'));
    if (!hasLabel) return TextSpan(text: value);
    return TextSpan(
      children: [
        TextSpan(
          text: value.substring(0, colon + 1),
          style: base.copyWith(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: value.substring(colon + 1)),
      ],
    );
  }
}

class _AdviceBox extends StatelessWidget {
  const _AdviceBox({
    required this.advice,
    required this.palette,
    required this.size,
  });

  final ArticleAdvice advice;
  final ReaderPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: palette.adviceFrame,
    fillWidth: true,
    shadow: false,
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome_rounded, size: 14, color: palette.eyebrow),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                advice.title.toUpperCase(),
                style: HeritageText.sans(
                  size: 10.5,
                  weight: 700,
                  color: palette.eyebrow,
                  letterSpacing: .5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          advice.body,
          style: HeritageText.reading(
            size: size,
            color: palette.body,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}

/// Đoạn xem trước của mục đang khóa: mờ dần về cuối và nút mở khóa.
class _Teaser extends StatelessWidget {
  const _Teaser({
    required this.view,
    required this.palette,
    required this.fontSize,
    required this.onUnlock,
    required this.buyOneGetBoth,
  });

  final ReaderView view;
  final ReaderPalette palette;
  final int fontSize;
  final VoidCallback onUnlock;
  final bool buyOneGetBoth;

  @override
  Widget build(BuildContext context) {
    final blocks = view.article.blocks
        .where((b) => b.kind == ArticleBlockKind.paragraph)
        .toList(growable: false);
    final teaser = blocks.isEmpty ? null : blocks.first.text;
    final cost = view.section.coinCost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (teaser != null)
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
              stops: [0, .55, 1],
            ).createShader(rect),
            child: Text(
              teaser,
              maxLines: 7,
              overflow: TextOverflow.clip,
              style: HeritageText.reading(
                size: fontSize.toDouble(),
                color: palette.body,
              ),
            ),
          )
        else
          Text(
            'Mục này chứa luận giải riêng cho lá số của bạn.',
            style: HeritageText.reading(
              size: fontSize.toDouble(),
              color: palette.muted,
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Phần còn lại là luận giải chi tiết dành riêng cho lá số này.',
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11,
            weight: 400,
            color: palette.muted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        HeritageCapsButton(
          label: cost > 0
              ? 'Mở khóa $cost Xu để đọc tiếp'
              : 'Mở khóa để đọc tiếp',
          expand: true,
          leading: Icons.lock_open_rounded,
          onPressed: onUnlock,
        ),
        if (buyOneGetBoth) ...[
          const SizedBox(height: 8),
          Text(
            'Mua 1 mục đọc được cả Bản Tinh Gọn và Bản Chuyên Sâu.',
            textAlign: TextAlign.center,
            style: HeritageText.sans(
              size: 10,
              weight: 400,
              color: palette.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({
    required this.palette,
    required this.message,
    this.loading = false,
    this.action,
    this.onAction,
  });

  final ReaderPalette palette;
  final String message;
  final bool loading;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      children: [
        if (loading) ...[
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          message,
          textAlign: TextAlign.center,
          style: HeritageText.sans(
            size: 11.5,
            weight: 400,
            color: palette.muted,
            height: 1.5,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 12),
          HeritageCapsButton(
            label: action!,
            size: HeritageCapsSize.pill,
            fontSize: 11,
            tone: palette.toolTone,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}
