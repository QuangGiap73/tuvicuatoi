import 'package:flutter/painting.dart';

/// Màu của design system v15 "Tử Vi Hoàng Gia".
///
/// Giá trị lấy từ `DESIGN_TOKENS.json` và bố cục AU-02 của bộ handoff.
/// Chưa thay thế `MysticColors` (giao diện tối cũ); hai bộ cùng tồn tại cho
/// đến khi mọi màn được chuyển sang v15.
abstract final class HeritageColors {
  // Nền giấy dó.
  static const parchmentTop = Color(0xFFF5EAD4);
  static const parchmentMid = Color(0xFFEFE1C5);
  static const parchmentBottom = Color(0xFFE5D1AC);

  // Chữ.
  static const ink = Color(0xFF241914);
  static const inkMuted = Color(0xFF6B5B53);
  static const inkLabel = Color(0xFF5B4333);
  static const crimson = Color(0xFF7D1E16);
  static const bronze = Color(0xFF9A7234);
  static const onCrimson = Color(0xFFFFF8E8);
  static const onGold = Color(0xFF5C1E10);
  static const onDarkGold = Color(0xFFF6E0AC);

  // Vàng viền / nhấn.
  static const gold = Color(0xFFC9A35B);
  static const goldLine = Color(0xFFD4AF37);
  static const goldHighlight = Color(0xFFF5DC93);

  // Bề mặt.
  static const silkIvory = Color(0xFFFFFDF8);
  static const lacquerTop = Color(0xFF8F2118);
  static const lacquerBottom = Color(0xFF4D0D09);

  // "Phòng Nghi Lễ": nền gỗ gụ tối của các màn soi/quét (TC-03, TC-04...).
  static const ritualTop = Color(0xFF2F1C15);
  static const ritualMid = Color(0xFF150D0B);
  static const ritualBottom = Color(0xFF0C0706);
  static const ritualBar = Color(0xFF140E0C);
  static const ritualTitle = Color(0xFFF7F1E5);
  static const ritualText = Color(0xFFD8C4AF);
  static const ritualGold = Color(0xFFD4AF37);
  static const ritualGoldSoft = Color(0xFFF0D388);
  static const ritualMint = Color(0xFF6EE7B7);
  static const ritualDanger = Color(0xFFFCA5A5);

  static const cardShadow = Color(0x352E1206);
  static const controlShadow = Color(0x552E1206);

  static const parchmentGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [parchmentTop, parchmentMid, parchmentBottom],
  );
}

/// Kiểu chữ v15: Lora cho tiêu đề, Be Vietnam Pro cho nội dung.
///
/// Tham số `size` luôn là **cỡ của bản thiết kế** (khung ~362px, nhãn chỉ
/// 9–11px). Khi dựng [TextStyle], cỡ này được đổi sang cỡ thật trên máy bằng
/// [comfortable] để chữ dễ đọc và đồng bộ ở mọi màn — chỉnh thang chữ chỉ
/// cần sửa ở đó.
abstract final class HeritageText {
  static const serifFamily = 'Lora';
  static const sansFamily = 'BeVietnamPro';

  /// Cỡ chữ nhỏ nhất của ứng dụng (nhãn viết hoa, chú thích).
  static const minSize = 12.0;

  /// Đổi cỡ trong bản thiết kế sang cỡ êm mắt trên điện thoại.
  ///
  /// * ≤ 10.5 (nhãn, chú thích) → 12
  /// * 11 – 13.5 (nội dung, nút) → cỡ nguyên + 2: 11→13, 12→14, 13→15
  /// * 14 – 19.5 (tiêu đề nhỏ) → +1.5
  /// * ≥ 20 (tiêu đề lớn, số) → +1
  ///
  /// Hàm đơn điệu nên thứ bậc chữ của thiết kế được giữ nguyên.
  static double comfortable(double design) {
    if (design <= 10.5) return minSize;
    if (design < 14) return design.floorToDouble() + 2;
    if (design < 20) return design + 1.5;
    return design + 1;
  }

  /// Lora là font biến thiên (trục `wght`), nên chọn độ đậm bằng
  /// [FontVariation] thay vì khai báo từng file.
  static TextStyle serif({
    required double size,
    int weight = 700,
    Color color = HeritageColors.ink,
    double? height,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: serifFamily,
    fontSize: comfortable(size),
    fontWeight: _weightOf(weight),
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle sans({
    required double size,
    int weight = 400,
    Color color = HeritageColors.ink,
    double? height,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: sansFamily,
    fontSize: comfortable(size),
    fontWeight: _weightOf(weight),
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    // Số liệu lịch, Xu, giờ cần thẳng hàng.
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Chữ bài đọc dài: cỡ [size] là cỡ THẬT (px) do người đọc chọn trong cài
  /// đặt, không qua [comfortable].
  static TextStyle reading({
    required double size,
    Color color = HeritageColors.ink,
    int weight = 400,
    double height = 1.75,
  }) => TextStyle(
    fontFamily: sansFamily,
    fontSize: size,
    fontWeight: _weightOf(weight),
    color: color,
    height: height,
  );

  static FontWeight _weightOf(int weight) =>
      FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)];
}
