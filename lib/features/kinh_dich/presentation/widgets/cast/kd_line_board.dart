import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_dark_panel.dart';
import '../../../../../core/widgets/heritage/hexagram_glyph.dart';
import '../../providers/kd_cast_provider.dart';

/// Bảng 6 hào đang lập, hào 6 ở trên, hào 1 ở dưới như khi đọc quẻ.
class KdLineBoard extends ConsumerWidget {
  const KdLineBoard({super.key});

  static String _describe(int position, int? value) {
    if (value == null) return 'Hào $position: chưa gieo';
    final kind = switch (value) {
      6 => 'âm, hào động',
      7 => 'dương',
      8 => 'âm',
      _ => 'dương, hào động',
    };
    return 'Hào $position: $kind';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(kdCastProvider.select((s) => s.lines));
    return HeritageDarkPanel(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: [
                // Vùng thông báo: mỗi hào mới ghi, trình đọc màn hình đọc luôn
                // kết quả (hiệu ứng tung / chia bó không có trong cây đọc).
                Semantics(
                  liveRegion: true,
                  excludeSemantics: true,
                  label:
                      'Đã lập ${lines.length}/6 hào.'
                      '${lines.isEmpty ? '' : ' ${_describe(lines.length, lines.last)}'}',
                  child: Text(
                    'Đã lập ${lines.length}/6 hào',
                    style: HeritageText.sans(
                      size: 13,
                      weight: 600,
                      color: HeritageColors.ritualGoldSoft,
                    ),
                  ),
                ),
                const _Legend(),
              ],
            ),
            const SizedBox(height: 6),
            for (var position = 6; position >= 1; position--)
              _Row(
                position: position,
                value: position <= lines.length ? lines[position - 1] : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.position, required this.value});

  final int position;
  final int? value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: KdLineBoard._describe(position, value),
    excludeSemantics: true,
    child: SizedBox(
      height: 34,
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              'H$position',
              style: HeritageText.sans(
                size: 12.5,
                weight: 600,
                color: HeritageColors.ritualText,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: value == null
                  ? const _Placeholder()
                  : _Pop(
                      child: YaoBar(
                        yao: YaoMark.fromValue(value!),
                        width: 150,
                        height: 8,
                        color: HeritageColors.ritualGoldSoft,
                        movingColor: HeritageColors.ritualDanger,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 34),
        ],
      ),
    ),
  );
}

/// Hào mới ghi vào bảng nở ra một nhịp ngắn (không làm mờ, chỉ phóng nhẹ).
class _Pop extends StatelessWidget {
  const _Pop({required this.child});

  final Widget child;

  // Lớp vẽ riêng: phóng to / thu nhỏ chỉ làm lớp nhỏ này vẽ lại, không kéo theo
  // cả khung nền tối của bảng hào.
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: .6, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      child: child,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    height: 8,
    child: CustomPaint(painter: _DashPainter()),
  );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = HeritageColors.ritualText.withValues(alpha: .3)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width - 4; x += 9) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + 4, size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Chú giải: ○ là lão dương, × là lão âm (vẽ bằng icon để không phụ thuộc
/// font có ký tự này).
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = HeritageText.sans(
      size: 11.5,
      color: HeritageColors.ritualText,
    );
    const color = HeritageColors.ritualDanger;
    return Semantics(
      label: 'Chú giải: vòng tròn là hào dương động, dấu nhân là hào âm động',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Hào động: ', style: style),
            const Icon(Icons.circle_outlined, size: 11, color: color),
            Text(' / ', style: style),
            const Icon(Icons.close_rounded, size: 13, color: color),
          ],
        ),
      ),
    );
  }
}
