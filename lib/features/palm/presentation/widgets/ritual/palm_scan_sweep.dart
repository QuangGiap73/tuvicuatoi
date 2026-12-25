import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Tia sáng vàng đồng quét dọc ảnh trong lúc máy chủ giải mã. Tắt hoạt ảnh khi
/// không chạy hoặc khi hệ thống yêu cầu giảm chuyển động (đỡ tốn pin).
class PalmScanSweep extends StatefulWidget {
  const PalmScanSweep({required this.active, super.key});

  final bool active;

  @override
  State<PalmScanSweep> createState() => _PalmScanSweepState();
}

class _PalmScanSweepState extends State<PalmScanSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PalmScanSweep oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final animate = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => Align(
            alignment: Alignment(
              0,
              Curves.easeInOut.transform(_controller.value) * 2 - 1,
            ),
            child: const _Beam(),
          ),
        ),
      ),
    );
  }
}

class _Beam extends StatelessWidget {
  const _Beam();

  @override
  Widget build(BuildContext context) => Container(
    height: 3,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(2),
      gradient: const LinearGradient(
        colors: [
          Color(0x00F5DC93),
          HeritageColors.goldHighlight,
          Color(0x00F5DC93),
        ],
      ),
      boxShadow: const [
        BoxShadow(color: Color(0x99D4AF37), blurRadius: 14, spreadRadius: 1),
      ],
    ),
  );
}
