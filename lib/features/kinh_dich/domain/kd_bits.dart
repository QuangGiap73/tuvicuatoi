/// Phép tính thuần trên 6 hào của một quẻ, không cần máy chủ.
///
/// Quy ước (khớp trường `bits` của máy chủ): chuỗi 6 ký tự, **hào 1 (dưới
/// cùng) ở đầu chuỗi**, "1" = dương, "0" = âm. Giá trị một hào khi gieo:
/// 6 = lão âm (động), 7 = thiếu dương, 8 = thiếu âm, 9 = lão dương (động).
abstract final class KdBits {
  static final _valid = RegExp(r'^[01]{6}$');

  static bool isValid(String bits) => _valid.hasMatch(bits);

  /// Hào [line] (1..6) là dương?
  static bool isYang(String bits, int line) => bits[line - 1] == '1';

  /// 6 hào đã gieo → chuỗi bit của **bản quái** (động hay tĩnh đều tính theo
  /// cực tính hiện tại: 7 và 9 là dương, 6 và 8 là âm).
  static String fromLines(List<int> lines) {
    assert(lines.length == 6);
    return lines.map((v) => v == 7 || v == 9 ? '1' : '0').join();
  }

  /// Các hào động (1..6) của 6 hào đã gieo.
  static List<int> movingOf(List<int> lines) => [
    for (var i = 0; i < lines.length; i++)
      if (lines[i] == 6 || lines[i] == 9) i + 1,
  ];

  /// Đảo các hào trong [lines] (1..6).
  static String flip(String bits, Iterable<int> lines) {
    final out = bits.split('');
    for (final line in lines) {
      out[line - 1] = out[line - 1] == '1' ? '0' : '1';
    }
    return out.join();
  }

  /// **Biến quái**: đảo các hào động của bản quái.
  static String changed(String bits, Iterable<int> moving) =>
      flip(bits, moving);

  /// **Hỗ quái**: hạ quái là hào 2-3-4, thượng quái là hào 3-4-5.
  static String ho(String bits) => bits.substring(1, 4) + bits.substring(2, 5);

  /// **Thác quái** (đối): đảo cả 6 hào.
  static String thac(String bits) => flip(bits, const [1, 2, 3, 4, 5, 6]);

  /// **Tông quái** (đảo ngược thứ tự): hào trên xuống dưới.
  static String tong(String bits) => bits.split('').reversed.join();

  /// 3 hào dưới (hạ quái) và 3 hào trên (thượng quái).
  static String lower(String bits) => bits.substring(0, 3);
  static String upper(String bits) => bits.substring(3, 6);

  /// Dựng 6 hào đã gieo từ một quẻ và tập hào động: dùng cho "Lập lá quẻ từ
  /// cấu hình này" ở màn chi tiết quẻ.
  static List<int> toLines(String bits, Iterable<int> moving) {
    final set = moving.toSet();
    return [
      for (var line = 1; line <= 6; line++)
        isYang(bits, line)
            ? (set.contains(line) ? 9 : 7)
            : (set.contains(line) ? 6 : 8),
    ];
  }
}
