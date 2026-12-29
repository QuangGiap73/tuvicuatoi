/// Gợi ý cách đặt câu hỏi khi gieo quẻ: câu hỏi rõ thì lá quẻ và bài luận giải
/// mới sát. Chữ ở đây chỉ để hiển thị, không gửi đi đâu.
abstract final class KdQuestionGuide {
  /// Ba ý nên có trong một câu hỏi.
  static const steps = [
    'Việc cụ thể',
    'Thời điểm / đối tượng',
    'Điều muốn biết',
  ];

  /// Câu quá chung, khó xác định Dụng Thần.
  static const avoid =
      '“Tháng này thế nào?”, “Công việc ổn không?” — quá chung, khó chốt '
      'được Dụng Thần.';

  /// Câu hỏi tốt.
  static const prefer =
      '“Quý tới chuyển sang công ty X làm quản lý có thuận lợi và tăng thu '
      'nhập không?”';

  /// Câu hỏi mẫu, chạm để điền vào ô.
  static const samples = [
    'Quý tới đổi sang công việc mới có thuận lợi và tăng thu nhập không?',
    'Chuyện tình cảm giữa tôi và người ấy trong 6 tháng tới có tiến triển rõ '
        'không?',
    'Kế hoạch góp vốn mở cửa hàng cuối năm có thu hồi vốn đúng hạn không?',
  ];
}
