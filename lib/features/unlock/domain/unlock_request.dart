/// Một lần xin mở khóa bằng Xu, đủ để dựng bảng BS-04 mà không phụ thuộc màn
/// gọi (Luận giải, Chỉ tay, Kinh Dịch, Phong Thủy, Giấc Mơ).
class UnlockRequest {
  const UnlockRequest({
    required this.title,
    required this.originalCost,
    required this.balance,
    this.featureKey = readingSection,
    this.note,
  });

  /// Khoá tính năng của máy chủ khi kiểm tra voucher.
  static const readingSection = 'READING_SECTION';
  static const readingSectionEveryday = 'READING_SECTION_DOITHUONG';
  static const readingBundle = 'READING_BUNDLE';

  /// Món đang mở khóa, vd. "Bản mệnh và thân" hoặc "Mở trọn bộ 23 mục".
  final String title;

  /// Chi phí trước ưu đãi (Xu).
  final int originalCost;

  /// Số dư Ví Xu hiện tại.
  final int balance;
  final String featureKey;

  /// Dòng chú thích dưới tên món, vd. "Bản Chuyên Sâu".
  final String? note;

  /// Số Xu phải trả khi áp [discount] Xu ưu đãi (không âm).
  int payable(int discount) =>
      (originalCost - discount).clamp(0, originalCost).toInt();

  /// Số dư sau khi trả [payable] Xu; âm nghĩa là còn thiếu.
  int balanceAfter(int payable) => balance - payable;
}

/// Kết quả khi người dùng bấm "Xác nhận mở".
class UnlockConfirmation {
  const UnlockConfirmation({this.voucherCode});

  /// Mã ưu đãi đã được máy chủ chấp nhận (nếu có).
  final String? voucherCode;
}
