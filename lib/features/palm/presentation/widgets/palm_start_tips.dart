import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';

/// Phần cuối màn khởi động: người dùng sẽ nhận được gì và mẹo chụp để đường
/// chỉ tay rõ nét. Chỉ là chữ và biểu tượng (không khung, không bấm được) nên
/// không tranh sự chú ý với hai nút chính phía trên.
class PalmStartTips extends StatelessWidget {
  const PalmStartTips({super.key});

  static const _gains = [
    (Icons.timeline_rounded, 'Bản đồ 4 đường chỉ tay'),
    (Icons.auto_stories_outlined, '16 hồi luận giải'),
    (Icons.headphones_rounded, 'Nghe giọng đọc AI'),
    (Icons.touch_app_rounded, 'Chấm nốt ruồi'),
  ];

  static const _tips = [
    'Mở rộng các ngón, đặt lòng bàn tay vào giữa khung.',
    'Chụp dưới ánh sáng tự nhiên hoặc đèn trắng, tránh bóng đổ ngang lòng tay.',
    'Giữ chắc máy: ảnh càng nét, đường chỉ càng được nhận đúng.',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 28),
      const HeritageSectionTitle('Bạn Sẽ Nhận Được'),
      const SizedBox(height: 14),
      Wrap(
        runSpacing: 12,
        children: [
          for (final (icon, text) in _gains)
            FractionallySizedBox(
              widthFactor: .5,
              child: _Gain(icon: icon, text: text),
            ),
        ],
      ),
      const SizedBox(height: 26),
      const HeritageSectionTitle('Mẹo Chụp Cho Đường Chỉ Rõ Nét'),
      const SizedBox(height: 14),
      for (var i = 0; i < _tips.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == _tips.length - 1 ? 0 : 10),
          child: _Tip(number: i + 1, text: _tips[i]),
        ),
      const SizedBox(height: 8),
    ],
  );
}

class _Gain extends StatelessWidget {
  const _Gain({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: HeritageColors.bronze),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: HeritageText.sans(
            size: 11.5,
            weight: 600,
            color: HeritageColors.inkLabel,
            height: 1.3,
          ),
        ),
      ),
    ],
  );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: HeritageColors.gold),
        ),
        child: Text(
          '$number',
          style: HeritageText.sans(
            size: 10.5,
            weight: 700,
            color: HeritageColors.crimson,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            text,
            style: HeritageText.sans(
              size: 12,
              color: HeritageColors.inkLabel,
              height: 1.5,
            ),
          ),
        ),
      ),
    ],
  );
}
