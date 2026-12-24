import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';
import 'heritage_caps_button.dart';
import 'heritage_icon.dart';
import 'heritage_seal.dart';

/// Khung chung của các bottom sheet v15 (BS-03, BS-07...): nền lụa, viền vàng
/// phía trên, thanh kéo, tiêu đề có ấn sen và nút "Đóng". Nội dung đặt ở [child].
class HeritageSheetFrame extends StatelessWidget {
  const HeritageSheetFrame({
    required this.title,
    required this.child,
    this.onClose,
    super.key,
  });

  final String title;
  final Widget child;

  /// Mặc định đóng sheet hiện tại.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    // Bảng trượt lên bằng cách dời vị trí mỗi khung hình; có ranh giới vẽ thì
    // khung 9 mảnh, nút và chữ chỉ vẽ một lần rồi được dời nguyên khối.
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8EFDC), Color(0xFFEAD5AE)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: HeritageColors.gold, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 6,
                decoration: BoxDecoration(
                  color: HeritageColors.gold.withValues(alpha: .75),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const HeritageSeal(icon: HeritageIcons.lotusSmall, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HeritageText.serif(
                        size: 15,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                  HeritageCapsButton(
                    label: 'Đóng',
                    tone: HeritageTone.gold,
                    size: HeritageCapsSize.pill,
                    onPressed: onClose ?? () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
