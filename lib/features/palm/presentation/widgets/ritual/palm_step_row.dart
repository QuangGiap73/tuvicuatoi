import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';

enum PalmStepStatus { pending, running, done, failed }

/// Một dòng tiến trình trong nghi lễ quét: biểu tượng trạng thái, tên bước,
/// và thời gian thật đã chạy (hoặc nhãn "Đang luận" / "Lỗi").
class PalmStepRow extends StatelessWidget {
  const PalmStepRow({
    required this.index,
    required this.title,
    required this.status,
    this.took,
    this.runningLabel = 'Đang chạy',
    super.key,
  });

  final int index;
  final String title;
  final PalmStepStatus status;
  final Duration? took;
  final String runningLabel;

  @override
  Widget build(BuildContext context) {
    final active = status == PalmStepStatus.running;
    final dim = status == PalmStepStatus.pending;
    return Semantics(
      label: '$index. $title, ${_statusText()}',
      excludeSemantics: true,
      child: HeritageFrame(
        style: HeritageFrameStyle.cardDarkTile,
        fillWidth: true,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            SizedBox(width: 18, height: 18, child: _Icon(status)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$index. $title',
                style: HeritageText.sans(
                  size: 11.5,
                  weight: active ? 700 : 600,
                  color: dim
                      ? HeritageColors.ritualText.withValues(alpha: .55)
                      : const Color(0xFFEAE0D2),
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _statusText(),
              style: HeritageText.sans(
                size: 10,
                weight: 700,
                color: switch (status) {
                  PalmStepStatus.done => HeritageColors.ritualMint,
                  PalmStepStatus.running => HeritageColors.ritualGoldSoft,
                  PalmStepStatus.failed => HeritageColors.ritualDanger,
                  PalmStepStatus.pending =>
                    HeritageColors.ritualText.withValues(alpha: .55),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusText() => switch (status) {
    PalmStepStatus.done => took == null ? 'Xong' : _seconds(took!),
    PalmStepStatus.running => runningLabel,
    PalmStepStatus.failed => 'Lỗi',
    PalmStepStatus.pending => 'Chờ',
  };

  static String _seconds(Duration d) =>
      '${(d.inMilliseconds / 1000).toStringAsFixed(1)}s';
}

class _Icon extends StatelessWidget {
  const _Icon(this.status);

  final PalmStepStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    PalmStepStatus.done => const Icon(
      Icons.check_rounded,
      size: 18,
      color: HeritageColors.ritualMint,
    ),
    PalmStepStatus.running => const Padding(
      padding: EdgeInsets.all(2),
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: HeritageColors.ritualGoldSoft,
      ),
    ),
    PalmStepStatus.failed => const Icon(
      Icons.error_outline_rounded,
      size: 18,
      color: HeritageColors.ritualDanger,
    ),
    PalmStepStatus.pending => Icon(
      Icons.circle_outlined,
      size: 14,
      color: HeritageColors.ritualText.withValues(alpha: .45),
    ),
  };
}
