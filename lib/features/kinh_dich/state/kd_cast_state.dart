import 'package:flutter/foundation.dart';

import '../domain/kd_cast_request.dart';
import '../domain/kd_coin_toss.dart';
import '../domain/kd_error.dart';
import '../domain/kd_yarrow.dart';

/// Phòng gieo quẻ đang ở bước nào.
enum KdCastPhase {
  /// Đang gieo từng hào (hoặc đã đủ 6 hào, chờ lập quẻ).
  collecting,

  /// Đồng xu / cỏ thi đang chuyển động; hào chỉ được ghi khi xong.
  rolling,

  /// Đang gọi máy chủ để lập lá quẻ.
  casting,
}

/// Ba cách gieo trên phòng gieo quẻ (KD-01).
enum KdCastMode {
  coins('3 Đồng Xu'),
  maiHoa('Mai Hoa'),
  yarrow('Cỏ Thi');

  const KdCastMode(this.label);
  final String label;

  /// Cách gieo từng hào một (còn lại Mai Hoa do máy chủ lập cả quẻ).
  bool get isLineByLine => this != maiHoa;
}

/// Mai Hoa lập quẻ từ thời điểm hay từ các số.
enum KdMaiHoaKind {
  time('Theo giờ'),
  numbers('Theo số');

  const KdMaiHoaKind(this.label);
  final String label;
}

/// Nháp của một lần gieo. Chỉ nằm trong bộ nhớ, bỏ khi rời trang hoặc đổi tài
/// khoản (câu hỏi có thể mang thông tin riêng). Mỗi cách gieo giữ nháp riêng:
/// đổi sang cách khác rồi quay lại không mất các hào đã gieo.
@immutable
class KdCastState {
  const KdCastState({
    this.question = '',
    this.mode = KdCastMode.coins,
    this.maiHoaKind = KdMaiHoaKind.time,
    this.coinLines = const [],
    this.yarrowLines = const [],
    this.numbers = const ['', '', ''],
    this.lastToss,
    this.lastDraw,
    this.phase = KdCastPhase.collecting,
    this.castAt,
    this.error,
  });

  /// Điều đang hỏi. Tùy chọn khi gieo; cần khi luận giải hoặc lưu sổ.
  final String question;
  final KdCastMode mode;
  final KdMaiHoaKind maiHoaKind;

  /// Các hào đã gieo của từng cách, hào 1 (dưới cùng) trước; mỗi hào 6..9.
  final List<int> coinLines;
  final List<int> yarrowLines;

  /// Ba số của Mai Hoa theo số (dạng chữ như người dùng gõ); số thứ ba tùy chọn.
  final List<String> numbers;

  /// Lần tung đồng xu / rút cỏ thi gần nhất: đang chạy (khi [rolling]) hoặc
  /// vừa xong.
  final KdToss? lastToss;
  final KdYarrowDraw? lastDraw;
  final KdCastPhase phase;

  /// Thời điểm lập quẻ (giờ máy), gửi kèm để máy chủ tính Tứ Trụ.
  final DateTime? castAt;
  final KdException? error;

  static const lineCount = 6;

  /// Các hào của cách gieo đang chọn (Mai Hoa không có hào gieo tay).
  List<int> get lines => switch (mode) {
    KdCastMode.yarrow => yarrowLines,
    KdCastMode.coins => coinLines,
    KdCastMode.maiHoa => const [],
  };

  bool get rolling => phase == KdCastPhase.rolling;
  bool get casting => phase == KdCastPhase.casting;
  bool get isComplete => lines.length == lineCount;

  /// Hào kế tiếp cần gieo (1..6); 7 khi đã đủ.
  int get nextLine => lines.length + 1;

  /// Còn gieo thêm được (không đang chạy / đang lập quẻ, chưa đủ 6 hào).
  bool get canToss =>
      mode.isLineByLine && phase == KdCastPhase.collecting && !isComplete;

  /// Số nguyên dương người dùng đã gõ ở ô thứ [i] (0..2), hoặc `null`.
  int? number(int i) {
    final value = int.tryParse(numbers[i].trim());
    return value != null && value >= 1 ? value : null;
  }

  /// Hai số đầu hợp lệ; số thứ ba để trống hoặc hợp lệ.
  bool get numbersValid =>
      number(0) != null &&
      number(1) != null &&
      (numbers[2].trim().isEmpty || number(2) != null);

  /// Đủ điều kiện bấm "Lập quẻ" (gọi máy chủ) ở cách gieo đang chọn.
  bool get canSubmit => switch (mode) {
    KdCastMode.maiHoa => maiHoaKind == KdMaiHoaKind.time || numbersValid,
    _ => isComplete,
  };

  /// Tham số lập quẻ gửi máy chủ, hoặc `null` khi chưa đủ.
  KdCastRequest? get request {
    if (!canSubmit) return null;
    return switch (mode) {
      KdCastMode.coins => KdCastRequest.threeCoins(
        coinLines,
        timestamp: castAt,
      ),
      KdCastMode.yarrow => KdCastRequest.yarrow(
        yarrowLines,
        mode: '18_steps',
        timestamp: castAt,
      ),
      KdCastMode.maiHoa when maiHoaKind == KdMaiHoaKind.time =>
        KdCastRequest.maiHoaTime(timestamp: castAt),
      KdCastMode.maiHoa => KdCastRequest.maiHoaNumbers(
        number(0)!,
        number(1)!,
        thirdNumber: number(2),
        timestamp: castAt,
      ),
    };
  }

  KdCastState copyWith({
    String? question,
    KdCastMode? mode,
    KdMaiHoaKind? maiHoaKind,
    List<int>? lines,
    List<String>? numbers,
    KdToss? lastToss,
    KdYarrowDraw? lastDraw,
    KdCastPhase? phase,
    DateTime? castAt,
    bool clearCastAt = false,
    KdException? error,
    bool clearError = false,
  }) {
    final target = mode ?? this.mode;
    return KdCastState(
      question: question ?? this.question,
      mode: target,
      maiHoaKind: maiHoaKind ?? this.maiHoaKind,
      // `lines` ghi vào nháp của cách gieo đang chọn.
      coinLines: lines != null && target == KdCastMode.coins
          ? lines
          : coinLines,
      yarrowLines: lines != null && target == KdCastMode.yarrow
          ? lines
          : yarrowLines,
      numbers: numbers ?? this.numbers,
      lastToss: lastToss ?? this.lastToss,
      lastDraw: lastDraw ?? this.lastDraw,
      phase: phase ?? this.phase,
      castAt: clearCastAt ? null : (castAt ?? this.castAt),
      error: clearError ? null : (error ?? this.error),
    );
  }
}
