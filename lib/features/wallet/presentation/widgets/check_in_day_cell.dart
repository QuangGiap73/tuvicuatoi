import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../domain/wallet_models.dart';

/// Ô một ngày trong lưới Điểm Danh 7 ngày: đã nhận (đỏ son), hôm nay (viền đỏ,
/// chạm để nhận), chưa tới (ô lụa). Dùng ở Lịch Ngày và Kiếm Xu Miễn Phí.
class CheckInDayCell extends StatelessWidget {
  const CheckInDayCell({
    required this.day,
    required this.status,
    required this.busy,
    required this.onClaim,
    super.key,
  });

  final CheckInDay day;
  final CheckInDayStatus status;
  final bool busy;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final done = status == CheckInDayStatus.completed;
    final current = status == CheckInDayStatus.current;
    final missed = status == CheckInDayStatus.missed;
    final labelColor = done
        ? const Color(0xFFF5DC93)
        : current
        ? HeritageColors.crimson
        : HeritageColors.inkMuted;
    final reward = day.rewardCoins > 0 ? '+${day.rewardCoins}' : '';

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'N${day.day}',
          style: HeritageText.sans(
            size: 9,
            weight: 700,
            color: labelColor.withValues(alpha: .85),
          ),
        ),
        const SizedBox(height: 3),
        if (done)
          const Icon(Icons.check_rounded, size: 13, color: Color(0xFFF5DC93))
        else
          Text(
            reward,
            style: HeritageText.sans(
              size: 10,
              weight: 700,
              color: labelColor.withValues(alpha: missed ? .5 : 1),
            ),
          ),
      ],
    );

    final box = done || current
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: done ? Alignment.topLeft : Alignment.topCenter,
                end: done ? Alignment.bottomRight : Alignment.bottomCenter,
                colors: done
                    ? const [Color(0xFF8A2118), Color(0xFF54120D)]
                    : const [Color(0xFFFFF8E6), Color(0xFFF2DCAA)],
              ),
              border: Border.all(
                color: done ? const Color(0xFFD4AF37) : HeritageColors.crimson,
                width: done ? 1 : 1.5,
              ),
              boxShadow: current
                  ? const [
                      BoxShadow(
                        color: Color(0x2E7D1E16),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: content,
          )
        : HeritageFrame(
            style: HeritageFrameStyle.tile,
            shadow: false,
            padding: EdgeInsets.zero,
            // Khung không tự căn giữa nội dung như ô tô màu bên trên.
            child: Center(child: content),
          );

    return Semantics(
      button: current,
      label:
          'Ngày ${day.day}, ${done
              ? 'đã điểm danh'
              : current
              ? 'chạm để điểm danh'
              : 'chưa tới'}'
          '${reward.isEmpty ? '' : ', $reward Xu'}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: current && !busy ? onClaim : null,
        child: SizedBox(height: 52, child: box),
      ),
    );
  }
}
