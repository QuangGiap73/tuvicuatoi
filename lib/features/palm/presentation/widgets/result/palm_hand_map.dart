import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/palm_analysis.dart';
import '../../../domain/palm_geometry.dart';
import '../../../domain/palm_result.dart';
import '../../../state/palm_result_ui_state.dart';
import '../../providers/palm_result_provider.dart';
import '../../providers/palm_result_ui_provider.dart';

/// Ảnh vùng bàn tay (512×512) kèm 4 đường chỉ tay vẽ bằng nét vẽ riêng.
///
/// Hiệu năng: ảnh và lớp vẽ nằm trong hai [RepaintBoundary] riêng. Đổi đường
/// đang sáng chỉ vẽ lại lớp 4 nét (vài chục điểm), không động tới ảnh.
class PalmHandMap extends ConsumerStatefulWidget {
  const PalmHandMap({required this.data, this.interactive = true, super.key});

  final PalmResultData data;

  /// `true`: chạm vào ảnh để chọn đường gần nhất.
  final bool interactive;

  @override
  ConsumerState<PalmHandMap> createState() => _PalmHandMapState();
}

class _PalmHandMapState extends ConsumerState<PalmHandMap> {
  /// Ảnh tải lỗi: ẩn lớp nét vẽ để nút "Tải lại ảnh" không bị che.
  bool _imageFailed = false;

  String? get _url => widget.data.roiImageUrl ?? widget.data.neonImageUrl;

  @override
  void didUpdateWidget(PalmHandMap old) {
    super.didUpdateWidget(old);
    final oldUrl = old.data.roiImageUrl ?? old.data.neonImageUrl;
    if (oldUrl != _url) _imageFailed = false;
  }

  void _onImageFailed() {
    // errorBuilder chạy trong lúc dựng: báo lại sau khung hình này.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_imageFailed) setState(() => _imageFailed = true);
    });
  }

  Future<void> _reload() async {
    final ok = await ref
        .read(palmResultProvider(widget.data.scanId).notifier)
        .reload();
    if (!ok && mounted) {
      showHeritageSnack(context, 'Chưa tải lại được ảnh. Thử lại sau nhé.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = _url;
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: const Color(0x66000000),
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: url == null
                    ? const _ImageMissing()
                    : _MapImage(
                        url: url,
                        onFailed: _onImageFailed,
                        onReload: _reload,
                      ),
              ),
              // Chỉ có ảnh ROI mới khớp toạ độ đường; ảnh neon đã vẽ sẵn.
              if (widget.data.roiImageUrl != null && !_imageFailed)
                _LinesLayer(data: widget.data, interactive: widget.interactive),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapImage extends StatelessWidget {
  const _MapImage({
    required this.url,
    required this.onFailed,
    required this.onReload,
  });

  final String url;
  final VoidCallback onFailed;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: BoxFit.cover,
    // Ảnh ROI chỉ 512×512; giải mã đúng cỡ này là đủ cho cả khi phóng to.
    cacheWidth: 768,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    loadingBuilder: (_, child, progress) => progress == null
        ? child
        : const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: HeritageColors.ritualGoldSoft,
              ),
            ),
          ),
    errorBuilder: (_, _, _) {
      onFailed();
      return _ImageError(onReload: onReload);
    },
  );
}

class _ImageMissing extends StatelessWidget {
  const _ImageMissing();

  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      color: HeritageColors.ritualText,
    ),
  );
}

/// Ảnh không tải được (thường vì đường dẫn đã hết hạn): xin đường dẫn mới.
class _ImageError extends StatelessWidget {
  const _ImageError({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: onReload,
      icon: const Icon(
        Icons.refresh_rounded,
        size: 18,
        color: HeritageColors.ritualGoldSoft,
      ),
      label: Text(
        'Tải lại ảnh',
        style: HeritageText.sans(
          size: 11,
          weight: 700,
          color: HeritageColors.ritualGoldSoft,
        ),
      ),
    ),
  );
}

class _LinesLayer extends ConsumerWidget {
  const _LinesLayer({required this.data, required this.interactive});

  final PalmResultData data;
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (layer, highlight) = ref.watch(
      palmResultUiProvider.select((s) => (s.layer, s.line)),
    );
    if (layer != PalmMapLayer.analysis) return const SizedBox.shrink();
    final painted = RepaintBoundary(
      child: CustomPaint(
        painter: PalmLinesPainter(lines: data.drawLines, highlight: highlight),
      ),
    );
    if (!interactive) return IgnorePointer(child: painted);
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          final scale = palmRoiSize / box.maxWidth;
          final hit = data.lineAt(details.localPosition * scale);
          final ui = ref.read(palmResultUiProvider.notifier);
          hit == null ? ui.clearLine() : ui.toggleLine(hit);
        },
        child: painted,
      ),
    );
  }
}

/// Vẽ 4 đường chỉ tay. Đường đang chọn đậm và có quầng sáng, các đường còn
/// lại mờ đi; không đường nào được chọn thì cả 4 sáng đều.
class PalmLinesPainter extends CustomPainter {
  const PalmLinesPainter({required this.lines, this.highlight});

  final List<PalmDrawLine> lines;
  final PalmLineCode? highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / palmRoiSize;
    for (final line in lines) {
      final selected = highlight == line.code;
      final dimmed = highlight != null && !selected;
      final path = Path()
        ..moveTo(line.points.first.dx * scale, line.points.first.dy * scale);
      for (final p in line.points.skip(1)) {
        path.lineTo(p.dx * scale, p.dy * scale);
      }
      final color = line.color.withValues(alpha: dimmed ? .3 : 1);
      if (selected) {
        canvas.drawPath(
          path,
          Paint()
            ..color = line.color.withValues(alpha: .28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 13
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 4.2 : 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(PalmLinesPainter old) =>
      old.highlight != highlight || !identical(old.lines, lines);
}
