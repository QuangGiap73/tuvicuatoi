import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/widgets/heritage/heritage_caps_button.dart';

/// Nút "Thử lại". Khi máy chủ bắt chờ (lỗi 429) thì khóa và đếm ngược, hết
/// giờ tự mở lại.
class PalmRetryButton extends StatefulWidget {
  const PalmRetryButton({required this.onPressed, this.wait, super.key});

  final VoidCallback onPressed;
  final Duration? wait;

  @override
  State<PalmRetryButton> createState() => _PalmRetryButtonState();
}

class _PalmRetryButtonState extends State<PalmRetryButton> {
  Timer? _ticker;
  int _left = 0;

  @override
  void initState() {
    super.initState();
    _left = ((widget.wait?.inMilliseconds ?? 0) / 1000).ceil();
    if (_left > 0) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        setState(() => _left = _left > 0 ? _left - 1 : 0);
        if (_left <= 0) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HeritageCapsButton(
    label: _left > 0 ? 'Thử lại sau ${_left}s' : 'Thử lại',
    expand: true,
    leading: Icons.refresh_rounded,
    onPressed: _left > 0 ? null : widget.onPressed,
  );
}
