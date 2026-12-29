import '../../../domain/kd_coin_toss.dart';

/// Hai mặt đồng tiền cổ Càn Long Thông Bảo.
enum KdCoinSide {
  /// Mặt lưng, hai bên lỗ vuông là chữ Mãn: cổ pháp tính **Dương** (3 điểm).
  back,

  /// Mặt chữ "Càn Long Thông Bảo": cổ pháp tính **Âm** (2 điểm).
  front;

  /// Mặt nào ngửa khi ra [coin]; chưa tung (`null`) thì hiện mặt chữ.
  static KdCoinSide of(KdCoin? coin) =>
      coin == KdCoin.yang ? KdCoinSide.back : KdCoinSide.front;

  KdCoinSide get opposite => this == back ? front : back;
}
