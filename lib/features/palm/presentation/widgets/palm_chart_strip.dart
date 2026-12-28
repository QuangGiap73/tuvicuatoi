import 'package:flutter/material.dart';

import '../../domain/palm_viewer.dart';

/// Dải "Xem chỉ tay của …" đặt trên màn lá số và thẻ lá số đã lưu: đi thẳng
/// sang Tuệ Chỉ với người này làm người xem (giới tính, ngày sinh lấy từ lá
/// số, không phải nhập lại).
class PalmChartStrip extends StatelessWidget {
  const PalmChartStrip({required this.viewer, required this.onTap, super.key});

  final PalmViewer viewer;
  final VoidCallback onTap;

  static const _gold = Color(0xFFFFD66E);
  static const _cream = Color(0xFFFFE1A0);

  @override
  Widget build(BuildContext context) {
    final ready = viewer.isReady;
    return Semantics(
      button: true,
      label: 'Xem chỉ tay của ${viewer.name}',
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3A1B16), Color(0xFF1D1210)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC99532), width: 1.2),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x33FFD66E),
                    ),
                    child: const Icon(
                      Icons.back_hand_outlined,
                      color: _gold,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Xem chỉ tay của ${viewer.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _cream,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ready
                              ? 'Dùng sẵn giới tính & ngày sinh từ lá số'
                              : 'Lá số chưa có giới tính, cần bổ sung',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFD9CCAD),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _gold),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
