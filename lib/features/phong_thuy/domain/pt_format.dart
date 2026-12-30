/// Chữ số độ kiểu Việt: dấu phẩy thập phân, bỏ ",0" thừa (134,5 · 180).
String ptFormatDeg(double deg) {
  final s = deg.toStringAsFixed(1);
  return (s.endsWith('.0') ? s.substring(0, s.length - 2) : s).replaceAll(
    '.',
    ',',
  );
}

/// Số Xu có dấu chấm hàng nghìn kiểu Việt ("1.200").
String ptCoinText(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '$buffer';
}

/// Đưa số độ về vòng 0 ≤ độ < 360, làm tròn 0,1° để kéo mượt mà không sinh
/// trạng thái lẻ.
double ptRoundDeg(double deg) =>
    (((deg % 360) + 360) % 360 * 10).round() / 10 % 360;

/// Đọc số độ người dùng gõ (chấp nhận dấu phẩy hoặc chấm). Trả null nếu không
/// phải số hợp lệ; số ngoài 0–360 được đưa về vòng tròn.
double? ptParseDeg(String text) {
  final v = double.tryParse(text.trim().replaceAll(',', '.'));
  if (v == null || v.isNaN || v.isInfinite) return null;
  return ((v % 360) + 360) % 360;
}

/// 8 hướng chính theo độ (Bắc 0°, đi theo chiều kim đồng hồ).
const ptEightDirections = <(String, int)>[
  ('Bắc', 0),
  ('Đông Bắc', 45),
  ('Đông', 90),
  ('Đông Nam', 135),
  ('Nam', 180),
  ('Tây Nam', 225),
  ('Tây', 270),
  ('Tây Bắc', 315),
];

/// Viết tắt 8 hướng cho chip gọn (cùng thứ tự [ptEightDirections]).
const ptDirectionShort = ['B', 'ĐB', 'Đ', 'ĐN', 'N', 'TN', 'T', 'TB'];

/// Hướng chính gần nhất với [deg] (chỉ số trong [ptEightDirections]).
int ptNearestDirectionIndex(double deg) =>
    (((deg % 360) + 360) % 360 + 22.5) ~/ 45 % 8;

/// 8 quái: tên và ba vạch từ dưới lên (true = vạch liền).
const ptTrigramLines = <String, List<bool>>{
  'Càn': [true, true, true],
  'Đoài': [true, true, false],
  'Ly': [true, false, true],
  'Chấn': [true, false, false],
  'Tốn': [false, true, true],
  'Khảm': [false, true, false],
  'Cấn': [false, false, true],
  'Khôn': [false, false, false],
};
