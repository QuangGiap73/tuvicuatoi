import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';

/// Bảng "Cách đọc bảng Lục Hào": giải nghĩa ngắn từng cột cho người mới.
Future<void> showKdBoardGuideSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _GuideSheet(),
    );

const _items = [
  (
    'Lục Thú',
    'Sáu "thú" xếp theo ngày gieo: Thanh Long, Chu Tước, Câu Trần, Đằng Xà, '
        'Bạch Hổ, Huyền Vũ. Mỗi thú gợi một sắc thái của sự việc.',
  ),
  (
    'Lục Thân',
    'Mối quan hệ của hào với bản thân bạn: Phụ Mẫu, Huynh Đệ, Tử Tôn, Thê '
        'Tài, Quan Quỷ. Hào ứng với việc bạn hỏi được chọn làm Dụng Thần.',
  ),
  (
    'Can Chi · Hành',
    'Tên hào theo Nạp Giáp, ví dụ "Giáp Tý". Chữ màu ở cuối là ngũ hành '
        '(Kim, Mộc, Thủy, Hỏa, Thổ).',
  ),
  (
    'Thế · Ứng',
    'Thế là hào đại diện cho bạn; Ứng là hào đại diện cho người hoặc việc ở '
        'phía đối diện.',
  ),
  (
    'KV · Không Vong',
    'Hào bị "rỗng" trong tuần này, sức tác động yếu hơn bình thường.',
  ),
  (
    'Hào động',
    'Tô nền đỏ, kèm hào biến ở dòng dưới: đây là chỗ quẻ đang thay đổi.',
  ),
];

class _GuideSheet extends StatelessWidget {
  const _GuideSheet();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Khung bảng (tay nắm, tiêu đề, lề) chiếm khoảng 130px; phần còn lại cuộn.
    final maxBody = (media.size.height - media.padding.vertical - 150).clamp(
      220.0,
      900.0,
    );
    return HeritageSheetFrame(
      title: 'Cách đọc bảng Lục Hào',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBody),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (title, body) in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: HeritageText.sans(
                          size: 14,
                          weight: 700,
                          color: HeritageColors.crimson,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        body,
                        style: HeritageText.sans(
                          size: 13,
                          color: HeritageColors.inkLabel,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
