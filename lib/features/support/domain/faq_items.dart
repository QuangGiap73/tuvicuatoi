/// Một câu hỏi thường gặp.
class FaqItem {
  const FaqItem(this.question, this.answer);

  final String question;
  final String answer;
}

/// Nội dung FAQ nằm trong app (máy chủ chưa có API FAQ).
///
/// Chỉ ghi hướng dẫn thao tác đã đối chiếu với các màn hình của app; không
/// nêu giá, thời hạn hay chính sách hoàn tiền. Muốn thêm/sửa câu hỏi: chỉnh
/// danh sách này, không cần đụng tới giao diện.
const faqItems = <FaqItem>[
  FaqItem(
    'Làm sao nạp Xu hoặc mua gói VIP?',
    'Mở tab "Ví & Tôi", chạm "Nạp Xu / VIP", chọn gói rồi thanh toán theo '
        'hướng dẫn trên màn hình.',
  ),
  FaqItem(
    'Tôi đã thanh toán nhưng chưa thấy Xu được cộng?',
    'Mở tab "Ví & Tôi" → "Đơn Thanh Toán" để xem trạng thái đơn. Nếu đơn đã '
        'thanh toán mà Xu chưa về, hãy nhắn ở tab "Chat CSKH" kèm mã đơn hoặc '
        'ảnh biên lai để đội hỗ trợ kiểm tra giúp bạn.',
  ),
  FaqItem(
    'Có cách nào kiếm thêm Xu miễn phí không?',
    'Có. Ở tab "Ví & Tôi", chạm "Kiếm Xu" để xem các nhiệm vụ nhận Xu hiện '
        'có.',
  ),
  FaqItem(
    'Xu và gói VIP có dùng chung giữa Website và ứng dụng không?',
    'Xu và gói VIP gắn với tài khoản của bạn. Hãy đăng nhập cùng một tài '
        'khoản ở cả hai nơi; nếu thấy số dư khác nhau, nhắn cho CSKH để được '
        'kiểm tra.',
  ),
  FaqItem(
    'Tôi quên mật khẩu thì làm thế nào?',
    'Ở màn đăng nhập, chạm "Quên mật khẩu?", nhập email đã đăng ký, nhập mã '
        '6 số được gửi tới email rồi đặt mật khẩu mới.',
  ),
  FaqItem(
    'Đổi mật khẩu hoặc xóa tài khoản ở đâu?',
    'Mở tab "Ví & Tôi" → "Mật Khẩu & Bảo Mật". Tài khoản đăng nhập bằng '
        'Google hoặc Apple không có mật khẩu riêng để đổi.',
  ),
];
