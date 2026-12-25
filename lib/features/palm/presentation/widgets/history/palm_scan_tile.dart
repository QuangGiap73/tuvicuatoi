import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../../core/widgets/heritage/heritage_icon.dart';
import '../../../../../core/widgets/heritage/heritage_seal.dart';
import '../../../domain/palm_history_format.dart';
import '../../../domain/palm_scan.dart';
import '../../providers/palm_history_provider.dart';
import 'palm_scan_actions.dart';

/// Thẻ một lần quét: ảnh nhỏ, tên, tay · ngày, nhãn trạng thái và nút "⋯".
class PalmScanTile extends ConsumerWidget {
  const PalmScanTile({required this.scan, super.key});

  final PalmScanSummary scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(
      palmHistoryProvider.select((s) => s.busyIds.contains(scan.scanId)),
    );
    final subtitle = palmScanSubtitle(scan);
    final confidence = (scan.confidence * 100).round();
    return RepaintBoundary(
      child: Opacity(
        opacity: busy ? .5 : 1,
        child: GestureDetector(
          onLongPress: busy
              ? null
              : () => PalmScanActions.showMenu(context, ref, scan),
          child: HeritageFrame(
            style: HeritageFrameStyle.cardCompact,
            fillWidth: true,
            padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
            onTap: busy ? null : () => PalmScanActions.open(context, ref, scan),
            child: Row(
              children: [
                _Thumb(url: scan.neonImageUrl ?? scan.roiImageUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        palmScanTitle(scan),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HeritageText.serif(size: 12, height: 1.25),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HeritageText.sans(
                            size: 10,
                            weight: 400,
                            color: HeritageColors.inkMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (!scan.hasReading)
                            const _Tag('Chưa có luận giải', warn: true)
                          else if (scan.isUnlockedFull)
                            const _Tag('Đã mở đủ 16 hồi')
                          else
                            const _Tag('Mở một phần'),
                          if (confidence > 0) _Tag('Tin cậy $confidence%'),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Thao tác',
                  onPressed: busy
                      ? null
                      : () => PalmScanActions.showMenu(context, ref, scan),
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: HeritageColors.bronze,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ảnh vuông nhỏ; lỗi hoặc hết hạn thì thay bằng ấn Tuệ Chỉ. Giải mã đúng cỡ
/// nhỏ, ảnh chỉ nằm trong bộ nhớ.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.url});

  final String? url;

  static const _size = 52.0;

  @override
  Widget build(BuildContext context) {
    const fallback = HeritageSeal(icon: HeritageIcons.pillarPalm, size: _size);
    final url = this.url;
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: _size,
        height: _size,
        child: ColoredBox(
          color: const Color(0xFF2A1A16),
          child: Image.network(
            url,
            fit: BoxFit.cover,
            cacheWidth: 112,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const Center(child: fallback),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: warn ? const Color(0x1AA13A2C) : const Color(0x26C9A35B),
      border: Border.all(
        color: warn ? const Color(0x80A13A2C) : const Color(0xB3C9A35B),
      ),
    ),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 9.5,
        weight: 700,
        color: warn ? const Color(0xFF9B1C1C) : HeritageColors.crimson,
      ),
    ),
  );
}
