import 'package:flutter/material.dart';

import '../../theme/heritage_tokens.dart';
import 'heritage_frame.dart';

/// Ô tìm kiếm v15: khung vàng một lớp, icon kính lúp, nút xoá khi có chữ.
///
/// Theme tối của ứng dụng gán viền cho mọi `TextField`, nên mọi viền của
/// `InputDecoration` đều được tắt rõ ràng; nếu không, một viền thứ hai hiện ra
/// bên trong khung vàng. Chiều cao cố định giúp ô là ranh giới bố cục: gõ chữ
/// không làm đo lại phần còn lại của trang. Chỉ nút xoá lắng nghe nội dung ô,
/// nên gõ phím không dựng lại khung.
class HeritageSearchField extends StatelessWidget {
  const HeritageSearchField({
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onCleared,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  /// Gọi khi bấm nút xoá (ô đã được làm rỗng). Thường dùng để áp dụng ngay,
  /// không chờ độ trễ như khi đang gõ.
  final VoidCallback? onCleared;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final inputStyle = HeritageText.sans(
      size: 12.5,
      weight: 500,
      color: HeritageColors.ink,
    );
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: HeritageFrame(
        style: HeritageFrameStyle.field,
        fillWidth: true,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(18, 0, 6, 0),
        // Khung không tự căn giữa nội dung trong chiều cao cố định.
        child: Center(
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 18,
                color: HeritageColors.bronze,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  style: inputStyle,
                  cursorColor: HeritageColors.crimson,
                  cursorHeight: 16,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintMaxLines: 1,
                    hintStyle: inputStyle.copyWith(
                      fontWeight: FontWeight.w400,
                      overflow: TextOverflow.ellipsis,
                      color: HeritageColors.inkMuted.withValues(alpha: .75),
                    ),
                  ),
                ),
              ),
              _ClearButton(
                controller: controller,
                onPressed: () {
                  controller.clear();
                  onCleared?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.controller, required this.onPressed});

  final TextEditingController controller;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          if (value.text.isEmpty) return const SizedBox(width: 12);
          return IconButton(
            onPressed: onPressed,
            tooltip: 'Xoá từ khoá',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.close_rounded,
              size: 17,
              color: HeritageColors.bronze,
            ),
          );
        },
      );
}
