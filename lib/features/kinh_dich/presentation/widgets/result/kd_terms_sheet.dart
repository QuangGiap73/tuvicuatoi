import 'package:flutter/material.dart';

import '../../../../../core/theme/heritage_tokens.dart';
import '../../../../../core/widgets/heritage/heritage_sheet_frame.dart';

/// Bảng "Các từ này nghĩa là gì?": giải thích ngắn các mục của khối "Chi tiết
/// lập quẻ" cho người mới. Nội dung viết lại cho dễ hiểu, không thay thế sách.
Future<void> showKdTermsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TermsSheet(),
    );

const _terms = [
  (
    'Tứ Trụ',
    'Giờ, ngày, tháng, năm lúc gieo quẻ, mỗi trụ viết bằng một cặp Can Chi '
        '(ví dụ "Đinh Sửu").',
  ),
  (
    'Tiết khí',
    'Một trong 24 mốc của năm như Lập Xuân, Đông Chí. Cho biết quẻ được gieo '
        'vào thời khí nào.',
  ),
  (
    'Nhật thần',
    'Địa chi của ngày gieo. Ngày được coi là "chủ soái" của quẻ: hào được '
        'ngày sinh hay hợp thì thêm sức, hào bị ngày khắc thì yếu đi.',
  ),
  (
    'Nguyệt lệnh',
    'Địa chi của tháng gieo, cho biết một hào đang vượng hay suy theo mùa.',
  ),
  (
    'Tuần Không',
    'Hai địa chi "trống" của tuần mười ngày chứa ngày gieo. Hào mang một '
        'trong hai chi này gọi là Không Vong, sức tác động yếu hơn bình thường.',
  ),
  (
    'Nguyệt Phá',
    'Địa chi xung với chi của tháng gieo. Hào mang chi này bị tháng "phá", '
        'thường kém vững.',
  ),
  (
    'Nhật Xung',
    'Địa chi xung với chi của ngày gieo. Hào mang chi này bị ngày "xung", dễ '
        'bất ổn hoặc có biến động.',
  ),
];

class _TermsSheet extends StatelessWidget {
  const _TermsSheet();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxBody = (media.size.height - media.padding.vertical - 150).clamp(
      220.0,
      900.0,
    );
    return HeritageSheetFrame(
      title: 'Các từ trong lá quẻ',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBody),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (title, body) in _terms)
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
