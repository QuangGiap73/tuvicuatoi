import 'package:flutter/foundation.dart';

import 'pt_mountains.dart';

/// Tình trạng của góc đo so với ranh giới các Sơn.
enum PtLineStatus {
  /// Nằm giữa Sơn, dùng Hạ Quái.
  haQuai('HA_QUAI'),

  /// Lệch nhẹ về một bên (≥ 3°), nên đo lại.
  warningKiem('WARNING_KIEM'),

  /// Lệch nhiều (≥ 4,5°): Kiêm hướng, nên xét Thế Quái.
  kiemHuong('KIEM_HUONG'),

  /// Sát ranh giữa hai Sơn (≤ 1,5°).
  tieuKhongVong('TIEU_KHONG_VONG'),

  /// Sát ranh giữa hai quái (≤ 1,5°).
  daiKhongVong('DAI_KHONG_VONG'),
  unknown('');

  const PtLineStatus(this.api);

  final String api;

  static PtLineStatus parse(String? api) {
    for (final s in values) {
      if (s.api == api && s != unknown) return s;
    }
    return unknown;
  }

  /// Góc đo đáng ngờ: nên đo lại chậm rãi tại cửa chính.
  bool get needsRecheck => this != haQuai && this != unknown;
}

/// Kết quả đọc la bàn **tại chỗ** (không cần mạng) cho một góc đo. Dùng để hiện
/// "Tọa Tý · Hướng Ngọ" ngay khi kéo; số liệu chính thức vẫn do `analyze` trả.
///
/// Cài lại đúng công thức của bản web (hàm tính La Kinh) và được đối chiếu
/// bằng test với máy chủ ở tâm và sát ranh mọi Sơn.
@immutable
class PtCompassReading {
  const PtCompassReading({
    required this.normalizedDeg,
    required this.sittingDeg,
    required this.facing,
    required this.sitting,
    required this.offsetFromCenterDeg,
    required this.boundaryDistanceDeg,
    required this.quaiBoundaryDistanceDeg,
    required this.lineStatus,
    required this.recommendTheQuai,
    this.khongVong,
    this.kiemMountain,
  });

  /// Ngưỡng (độ) của web: sát ranh, cảnh báo lệch, Kiêm hướng.
  static const khongVongTolerance = 1.5;
  static const kiemWarningThreshold = 3.0;
  static const theQuaiThreshold = 4.5;

  factory PtCompassReading.at(double degrees) {
    final deg = _mod360(degrees);
    final index = (((deg + 7.5) % 360) / 15).floor() % 24;
    final facing = ptMountains[index];
    final sitting = ptMountains[(index + 12) % 24];
    final offset = (deg - facing.centerDeg + 540) % 360 - 180;
    final abs = offset.abs();
    final boundary = _round2(7.5 - abs);
    final v = ((deg - 22.5) % 45 + 45) % 45;
    final quaiBoundary = _round2(v < 45 - v ? v : 45 - v);

    String? khongVong;
    var status = PtLineStatus.haQuai;
    if (quaiBoundary <= khongVongTolerance) {
      khongVong = 'Đại Không Vong';
      status = PtLineStatus.daiKhongVong;
    } else if (boundary <= khongVongTolerance) {
      khongVong = 'Tiểu Không Vong';
      status = PtLineStatus.tieuKhongVong;
    } else if (abs >= theQuaiThreshold) {
      status = PtLineStatus.kiemHuong;
    } else if (abs >= kiemWarningThreshold) {
      status = PtLineStatus.warningKiem;
    }
    final kiem = abs >= 1.5
        ? ptMountains[(index + (offset >= 0 ? 1 : -1) + 24) % 24]
        : null;
    return PtCompassReading(
      normalizedDeg: _round2(deg),
      sittingDeg: _round2(_mod360(deg + 180)),
      facing: facing,
      sitting: sitting,
      offsetFromCenterDeg: _round2(offset),
      boundaryDistanceDeg: boundary,
      quaiBoundaryDistanceDeg: quaiBoundary,
      lineStatus: status,
      recommendTheQuai: abs >= theQuaiThreshold || khongVong != null,
      khongVong: khongVong,
      kiemMountain: kiem,
    );
  }

  /// Góc đo đã chuẩn hóa 0 ≤ độ < 360, làm tròn 2 số lẻ.
  final double normalizedDeg;

  /// Góc ngược lại (lưng nhà).
  final double sittingDeg;

  /// Sơn hướng (mặt tiền) và Sơn tọa (lưng nhà).
  final PtMountain facing;
  final PtMountain sitting;

  /// Độ lệch so với tâm Sơn, âm là lệch về phía Sơn trước.
  final double offsetFromCenterDeg;

  /// Khoảng cách tới ranh giới Sơn gần nhất (độ).
  final double boundaryDistanceDeg;

  /// Khoảng cách tới ranh giới quái gần nhất (độ).
  final double quaiBoundaryDistanceDeg;
  final PtLineStatus lineStatus;

  /// Nên xét Thế Quái thay Hạ Quái.
  final bool recommendTheQuai;

  /// "Đại Không Vong" / "Tiểu Không Vong" khi sát ranh.
  final String? khongVong;

  /// Sơn bên cạnh mà hướng nhà đang lệch về (Kiêm), khi lệch ≥ 1,5°.
  final PtMountain? kiemMountain;

  static double _mod360(double v) => ((v % 360) + 360) % 360;

  /// Làm tròn 2 số lẻ **như JavaScript** (`Math.round` làm tròn nửa lên).
  static double _round2(double v) => (v * 100 + 0.5).floorToDouble() / 100;
}

/// Vận (1–9) theo năm xây dựng, Tam Nguyên Cửu Vận: mỗi Vận 20 năm, Vận 1 bắt
/// đầu từ 1864. Vd. 2004–2023 là Vận 8, 2024–2043 là Vận 9.
int ptVanForYear(int year) {
  final period = ((year - 1864) / 20).floor();
  return ((period % 9) + 9) % 9 + 1;
}
