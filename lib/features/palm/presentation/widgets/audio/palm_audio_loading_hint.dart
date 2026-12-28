import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';

/// Dòng báo khi đang chờ máy chủ tạo giọng đọc. Chờ lâu hơn [slowAfter] thì
/// đổi lời để người nghe biết app không treo. Widget chỉ tồn tại lúc đang chờ,
/// nên bộ đếm giờ tự huỷ khi giọng đã sẵn sàng.
class PalmAudioLoadingHint extends StatefulWidget {
  const PalmAudioLoadingHint({
    this.slowAfter = const Duration(seconds: 6),
    super.key,
  });

  final Duration slowAfter;

  @override
  State<PalmAudioLoadingHint> createState() => _PalmAudioLoadingHintState();
}

class _PalmAudioLoadingHintState extends State<PalmAudioLoadingHint> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      _slow
          ? 'Giọng đọc lần đầu cần thêm chút thời gian để tạo. Bạn chờ giây lát nhé…'
          : 'Đang tạo giọng đọc…',
      textAlign: TextAlign.center,
      style: HeritageText.sans(
        size: 12,
        height: 1.5,
        color: HeritageColors.ritualText,
      ),
    ),
  );
}
