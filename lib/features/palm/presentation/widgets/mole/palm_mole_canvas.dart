import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/heritage/heritage_snack.dart';
import '../../../domain/palm_mole.dart';
import '../../../domain/palm_result.dart';
import '../../providers/palm_mole_provider.dart';
import '../../providers/palm_result_provider.dart';
import '../result/palm_roi_image.dart';
import 'palm_mole_dot.dart';

/// Ảnh vùng bàn tay để chấm nốt ruồi: chạm chỗ trống để đặt nốt, chạm nốt để
/// sửa, kéo nốt để dời.
///
/// Hiệu năng: ảnh nằm trong [RepaintBoundary] riêng và không phụ thuộc state
/// ghim; thêm/kéo/xoá nốt chỉ dựng lại lớp ghim (tối đa [palmMaxMoles] chấm).
class PalmMoleCanvas extends ConsumerStatefulWidget {
  const PalmMoleCanvas({
    required this.data,
    required this.onEditPin,
    required this.onNewPin,
    super.key,
  });

  final PalmResultData data;

  /// Mở bảng chỉnh nốt [id] (sau khi đặt nốt mới hoặc chạm vào nốt).
  final ValueChanged<String> onEditPin;

  /// Mở bảng chỉnh cho nốt vừa đặt (chưa lưu: đóng bảng thì nốt bị gỡ).
  final ValueChanged<String> onNewPin;

  @override
  ConsumerState<PalmMoleCanvas> createState() => _PalmMoleCanvasState();
}

class _PalmMoleCanvasState extends ConsumerState<PalmMoleCanvas> {
  bool _imageFailed = false;

  PalmMoleController get _controller =>
      ref.read(palmMoleProvider(widget.data.scanId).notifier);

  void _onFailed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_imageFailed) setState(() => _imageFailed = true);
    });
  }

  Future<void> _reload() async {
    final ok = await ref
        .read(palmResultProvider(widget.data.scanId).notifier)
        .reload();
    if (!mounted) return;
    if (ok) {
      setState(() => _imageFailed = false);
    } else {
      showHeritageSnack(context, 'Chưa tải lại được ảnh. Thử lại sau nhé.');
    }
  }

  void _tapAt(Offset local, double size) {
    final id = _controller.addPin(local.dx / size, local.dy / size);
    if (id == null) {
      final state = ref.read(palmMoleProvider(widget.data.scanId));
      if (state.isFull) {
        showHeritageSnack(
          context,
          'Tối đa $palmMaxMoles nốt ruồi. Xóa bớt một nốt để chấm nốt khác.',
        );
      }
      return;
    }
    widget.onNewPin(id);
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth;
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x55F0D388)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: ColoredBox(
                    color: const Color(0x66000000),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: _imageFailed || widget.data.roiImageUrl == null
                          ? null
                          : (d) => _tapAt(d.localPosition, size),
                      child: RepaintBoundary(
                        child: PalmRoiImage(
                          url: widget.data.roiImageUrl,
                          onFailed: _onFailed,
                          onReload: _reload,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!_imageFailed)
              _PinsLayer(
                scanId: widget.data.scanId,
                size: size,
                onEditPin: widget.onEditPin,
              ),
          ],
        );
      },
    ),
  );
}

class _PinsLayer extends ConsumerWidget {
  const _PinsLayer({
    required this.scanId,
    required this.size,
    required this.onEditPin,
  });

  final String scanId;
  final double size;
  final ValueChanged<String> onEditPin;

  /// Vùng chạm tối thiểu 44dp quanh chấm 28dp.
  static const _touch = 44.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = palmMoleProvider(scanId);
    final pins = ref.watch(provider.select((s) => s.pins));
    final selected = ref.watch(provider.select((s) => s.selectedId));
    final controller = ref.read(provider.notifier);
    return Stack(
      children: [
        for (var i = 0; i < pins.length; i++)
          Positioned(
            key: ValueKey(pins[i].id),
            left: pins[i].x * size - _touch / 2,
            top: pins[i].y * size - _touch / 2,
            width: _touch,
            height: _touch,
            child: Semantics(
              button: true,
              label: 'Nốt ruồi số ${i + 1}, chạm để sửa, kéo để dời',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  controller.select(pins[i].id);
                  onEditPin(pins[i].id);
                },
                onPanStart: (_) => controller.select(pins[i].id),
                onPanUpdate: (d) {
                  // Đọc vị trí mới nhất: nhiều sự kiện kéo có thể đến trước khi
                  // khung hình dựng lại.
                  final now = ref.read(provider).pinById(pins[i].id);
                  if (now == null) return;
                  controller.movePin(
                    now.id,
                    now.x + d.delta.dx / size,
                    now.y + d.delta.dy / size,
                  );
                },
                child: Center(
                  child: PalmMoleDot(
                    number: i + 1,
                    tone: pins[i].tone,
                    selected: pins[i].id == selected,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
