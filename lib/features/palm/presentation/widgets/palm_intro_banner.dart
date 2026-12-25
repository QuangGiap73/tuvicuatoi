import 'package:flutter/material.dart';

import '../../../../core/assets/heritage_art.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_dark_panel.dart';

/// Thẻ gỗ gụ đầu màn "Tuệ Chỉ AI": tranh bàn tay mờ phía sau lời giới thiệu.
class PalmIntroBanner extends StatelessWidget {
  const PalmIntroBanner({super.key});

  @override
  Widget build(BuildContext context) => HeritageDarkPanel(
    padding: const EdgeInsets.all(12),
    child: Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const IgnorePointer(
              child: Image(
                // Chỉ cần nét mờ làm nền: giải mã nhỏ để đỡ tốn bộ nhớ.
                image: ResizeImage(
                  AssetImage(HeritageArt.posterPalm),
                  width: 720,
                ),
                fit: BoxFit.cover,
                opacity: AlwaysStoppedAnimation(.28),
                filterQuality: FilterQuality.low,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: HeritageCapsButton(
                  label: 'NHÂN TƯỚNG HỌC · AI U-NET',
                  decorative: true,
                  tone: HeritageTone.obsidian,
                  size: HeritageCapsSize.pill,
                  fontSize: 9,
                  letterSpacing: .6,
                  horizontalPadding: 14,
                  onPressed: null,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Giải Mã 4 Đường Tam Tài — 16 Hồi',
                style: HeritageText.serif(
                  size: 17,
                  color: const Color(0xFFFFF6E5),
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sinh Đạo · Trí Đạo · Tâm Đạo · Định Mệnh chuẩn xác kèm '
                'giọng đọc AI trầm ấm',
                style: HeritageText.sans(
                  size: 11,
                  color: const Color(0xFFDFCBB5),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
