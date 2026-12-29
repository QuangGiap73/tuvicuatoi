import 'dart:math';

/// Một mặt đồng xu khi gieo quẻ: Dương (3) hoặc Âm (2).
enum KdCoin {
  yin(2, 'Âm', '陰', 'Càn Long'),
  yang(3, 'Dương', '陽', 'Mặt lưng');

  const KdCoin(this.value, this.label, this.hanzi, this.faceName);

  /// Giá trị cộng của cổ pháp: mặt Dương 3, mặt Âm 2.
  final int value;
  final String label;
  final String hanzi;

  /// Mặt đồng tiền ngửa lên: mặt chữ "Càn Long" tính Âm, mặt lưng tính Dương.
  final String faceName;
}

/// Kết quả một lần tung 3 đồng xu = một hào.
///
/// Tổng 6 / 7 / 8 / 9 với xác suất đúng cổ pháp (đồng xu công bằng):
/// 6 (lão âm, hào động) 1/8 · 7 (thiếu dương) 3/8 · 8 (thiếu âm) 3/8 ·
/// 9 (lão dương, hào động) 1/8.
class KdToss {
  const KdToss(this.coins);

  /// Tung 3 đồng xu công bằng bằng [random].
  factory KdToss.roll(Random random) => KdToss([
    for (var i = 0; i < 3; i++) random.nextBool() ? KdCoin.yang : KdCoin.yin,
  ]);

  /// Đúng 3 đồng xu.
  final List<KdCoin> coins;

  /// Giá trị hào: 6, 7, 8 hoặc 9.
  int get value => coins.fold(0, (sum, c) => sum + c.value);

  bool get isYang => value == 7 || value == 9;

  /// Hào động: lão âm (6) và lão dương (9).
  bool get isMoving => value == 6 || value == 9;
}

/// Giờ địa chi theo đồng hồ: Tý 23–1h, Sửu 1–3h…
String kdHourBranch(DateTime time) => _branches[((time.hour + 1) ~/ 2) % 12];

const _branches = [
  'Tý',
  'Sửu',
  'Dần',
  'Mão',
  'Thìn',
  'Tỵ',
  'Ngọ',
  'Mùi',
  'Thân',
  'Dậu',
  'Tuất',
  'Hợi',
];
