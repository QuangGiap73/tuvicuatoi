import 'dart:math';

/// Một lần "biến" khi bói cỏ thi: chia bó làm hai, treo một cọng, đếm từng
/// đống theo bốn rồi bỏ phần đã đếm.
class KdYarrowChange {
  const KdYarrowChange._({
    required this.before,
    required this.leftPile,
    required this.rightPile,
    required this.leftRemainder,
    required this.rightRemainder,
  });

  /// Chia [before] cọng: đống trái [leftPile] cọng, phần còn lại ở đống phải.
  /// Treo 1 cọng từ đống phải; số dư khi đếm theo 4 (dư 0 tính là 4) của hai
  /// đống bị lấy ra.
  factory KdYarrowChange.split(int before, int leftPile) {
    assert(leftPile >= 1 && leftPile <= before - 1);
    final right = before - leftPile;
    return KdYarrowChange._(
      before: before,
      leftPile: leftPile,
      rightPile: right,
      leftRemainder: _remainder(leftPile),
      rightRemainder: _remainder(right - 1),
    );
  }

  static int _remainder(int pile) => pile % 4 == 0 ? 4 : pile % 4;

  final int before;
  final int leftPile;
  final int rightPile;
  final int leftRemainder;
  final int rightRemainder;

  /// Số cọng bị lấy ra: 1 cọng treo + hai số dư (5 hoặc 9 ở lần đầu; 4 hoặc 8
  /// ở hai lần sau).
  int get removed => 1 + leftRemainder + rightRemainder;

  int get after => before - removed;
}

/// Một hào bói bằng 49 cọng cỏ thi: ba lần biến liên tiếp.
///
/// Số cọng còn lại luôn là 24, 28, 32 hoặc 36; chia 4 ra giá trị hào:
/// 6 (lão âm) · 7 (thiếu dương) · 8 (thiếu âm) · 9 (lão dương) với xác suất
/// cổ pháp 1/16 · 5/16 · 7/16 · 3/16.
class KdYarrowDraw {
  const KdYarrowDraw(this.changes);

  /// Chia bó ngẫu nhiên. Đống trái được chọn đều trên một khoảng gồm bội số của
  /// 4 giá trị nên số dư khi đếm theo 4 đều nhau: đúng xác suất cổ pháp mà
  /// vẫn là một lần chia bó thật (không bốc thẳng giá trị hào).
  factory KdYarrowDraw.draw(Random random) {
    final changes = <KdYarrowChange>[];
    var stalks = stalkCount;
    for (var i = 0; i < 3; i++) {
      final choices = ((stalks - 1) ~/ 4) * 4;
      final change = KdYarrowChange.split(stalks, 1 + random.nextInt(choices));
      changes.add(change);
      stalks = change.after;
    }
    return KdYarrowDraw(changes);
  }

  /// Bó cỏ ban đầu: 49 cọng (50 bỏ đi một).
  static const stalkCount = 49;

  final List<KdYarrowChange> changes;

  /// Số cọng còn lại sau ba lần biến.
  int get remaining => changes.last.after;

  /// 6, 7, 8 hoặc 9.
  int get value => remaining ~/ 4;

  bool get isYang => value == 7 || value == 9;
  bool get isMoving => value == 6 || value == 9;
}
