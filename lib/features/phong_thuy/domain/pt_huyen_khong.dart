import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'pt_compass.dart';
import 'pt_mountains.dart';
import 'pt_stars.dart';

/// Chế độ lập tinh bàn.
enum PtChartMode {
  haQuai('HA_QUAI', 'Hạ Quái'),
  theQuai('THE_QUAI', 'Thế Quái'),
  unknown('', '');

  const PtChartMode(this.api, this.label);

  final String api;
  final String label;

  static PtChartMode parse(String? api) {
    for (final m in values) {
      if (m.api == api && m != unknown) return m;
    }
    return unknown;
  }
}

/// Một cung trên tinh bàn Huyền Không (lưới 3×3).
@immutable
class PtPalaceStars {
  const PtPalaceStars({
    required this.palace,
    required this.palaceNumber,
    required this.direction,
    required this.element,
    required this.vanStar,
    required this.shanStar,
    required this.xiangStar,
    required this.shanStatus,
    required this.xiangStatus,
    required this.isFacing,
    required this.isSitting,
    this.annualStar,
  });

  factory PtPalaceStars.fromJson(Map<String, dynamic> json) => PtPalaceStars(
    palace: jsonString(json['palace']),
    palaceNumber: jsonInt(json['palaceNumber']),
    direction: jsonString(json['direction']),
    element: jsonString(json['palaceElement']),
    vanStar: jsonInt(json['vanStar']),
    shanStar: jsonInt(json['shanStar']),
    xiangStar: jsonInt(json['xiangStar']),
    annualStar: jsonIntOrNull(json['annualStar']),
    shanStatus: PtStarStatus.parse(jsonStringOrNull(json['shanStatus'])),
    xiangStatus: PtStarStatus.parse(jsonStringOrNull(json['xiangStatus'])),
    isFacing: jsonBool(json['isFacingPalace']),
    isSitting: jsonBool(json['isSittingPalace']),
  );

  /// Tên cung ("Càn", "Trung" …) và số Lạc Thư.
  final String palace;
  final int palaceNumber;

  /// Hướng 8 phương ("Tây Bắc"; ô giữa là "Trung cung").
  final String direction;
  final String element;

  /// Vận tinh, Sơn tinh, Hướng tinh và sao Lưu niên của cung.
  final int vanStar;
  final int shanStar;
  final int xiangStar;
  final int? annualStar;
  final PtStarStatus shanStatus;
  final PtStarStatus xiangStatus;
  final bool isFacing;
  final bool isSitting;

  /// Các sao hiện có của cung (Sơn, Hướng, Lưu niên), bỏ sao thiếu.
  List<int> get activeStars => [shanStar, xiangStar, ?annualStar];
}

/// Ngoại lệ "Kiêm" của một sao nhập trung (Sơn bàn / Hướng bàn).
@immutable
class PtFlyEntry {
  const PtFlyEntry({
    required this.centerStar,
    required this.forward,
    required this.vanStarAtPalace,
    required this.refMountain,
    required this.substituteApplied,
  });

  factory PtFlyEntry.fromJson(Map<String, dynamic> json) => PtFlyEntry(
    centerStar: jsonInt(json['centerStar']),
    forward: jsonBool(json['forward'], true),
    vanStarAtPalace: jsonInt(json['vanStarAtPalace']),
    refMountain: jsonString(json['refMountain']),
    substituteApplied: jsonBool(json['substituteApplied']),
  );

  /// Sao nhập trung cung và chiều bay (thuận / nghịch).
  final int centerStar;
  final bool forward;
  final int vanStarAtPalace;
  final String refMountain;
  final bool substituteApplied;

  String get directionLabel => forward ? 'Bay Thuận (+)' : 'Bay Nghịch (-)';
}

/// La bàn do máy chủ tính cho hướng nhà (chính thức). Trường [facing] / [sitting]
/// tra từ bảng 24 Sơn cục bộ theo tên Sơn máy chủ trả.
@immutable
class PtServerCompass {
  const PtServerCompass({
    required this.normalizedDeg,
    required this.sittingDeg,
    required this.facing,
    required this.sitting,
    required this.offsetFromCenterDeg,
    required this.boundaryDistanceDeg,
    required this.lineStatus,
    required this.recommendTheQuai,
    this.khongVong,
    this.kiemMountain,
  });

  factory PtServerCompass.fromJson(Map<String, dynamic> json) {
    final facing = ptMountainByName(
      jsonString(jsonMap(json['facingMountain'])['name']),
    );
    final sitting = ptMountainByName(
      jsonString(jsonMap(json['sittingMountain'])['name']),
    );
    final deg = jsonDouble(json['normalizedDeg']);
    // Máy chủ luôn có Sơn; nếu tên lạ (bảng đổi) thì tính lại từ độ.
    final local = PtCompassReading.at(deg);
    return PtServerCompass(
      normalizedDeg: deg,
      sittingDeg: jsonDouble(json['sittingDeg'], local.sittingDeg),
      facing: facing ?? local.facing,
      sitting: sitting ?? local.sitting,
      offsetFromCenterDeg: jsonDouble(json['offsetFromCenterDeg']),
      boundaryDistanceDeg: jsonDouble(json['boundaryDistanceDeg']),
      lineStatus: PtLineStatus.parse(jsonStringOrNull(json['lineStatus'])),
      recommendTheQuai: jsonBool(json['recommendTheQuai']),
      khongVong: jsonStringOrNull(json['khongVong']),
      kiemMountain: ptMountainByName(jsonString(json['kiemMountain'])),
    );
  }

  final double normalizedDeg;
  final double sittingDeg;
  final PtMountain facing;
  final PtMountain sitting;
  final double offsetFromCenterDeg;
  final double boundaryDistanceDeg;
  final PtLineStatus lineStatus;
  final bool recommendTheQuai;
  final String? khongVong;
  final PtMountain? kiemMountain;
}

/// Tinh bàn Huyền Không của ngôi nhà.
@immutable
class PtHuyenKhong {
  const PtHuyenKhong({
    required this.van,
    required this.mode,
    required this.trachQuai,
    required this.trachGroup,
    required this.compass,
    required this.palaces,
    required this.patternCodes,
    required this.patternDescriptions,
    this.shanEntry,
    this.xiangEntry,
  });

  factory PtHuyenKhong.fromJson(Map<String, dynamic> json) {
    final palaces = jsonMap(json['palaces']);
    return PtHuyenKhong(
      van: jsonInt(json['van']),
      mode: PtChartMode.parse(jsonStringOrNull(json['mode'])),
      trachQuai: jsonString(json['trachQuai']),
      trachGroup: jsonString(json['trachGroup']),
      compass: PtServerCompass.fromJson(jsonMap(json['compass'])),
      palaces: {
        for (final e in palaces.entries)
          if (e.value is Map) e.key: PtPalaceStars.fromJson(jsonMap(e.value)),
      },
      patternCodes: jsonStrings(json['patternCodes']),
      patternDescriptions: jsonStrings(json['patternDescriptions']),
      shanEntry: json['shanEntry'] is Map
          ? PtFlyEntry.fromJson(jsonMap(json['shanEntry']))
          : null,
      xiangEntry: json['xiangEntry'] is Map
          ? PtFlyEntry.fromJson(jsonMap(json['xiangEntry']))
          : null,
    );
  }

  /// Vận của ngôi nhà (1–9) và chế độ Hạ / Thế Quái đã dùng.
  final int van;
  final PtChartMode mode;

  /// "Khảm trạch" và nhóm "Đông tứ trạch" / "Tây tứ trạch".
  final String trachQuai;
  final String trachGroup;
  final PtServerCompass compass;

  /// 9 cung, khóa là tên cung ("Càn", "Trung" …).
  final Map<String, PtPalaceStars> palaces;

  /// Cách cục nhận diện (mã + câu mô tả), vd. SONG_TINH_DAO_HUONG.
  final List<String> patternCodes;
  final List<String> patternDescriptions;
  final PtFlyEntry? shanEntry;
  final PtFlyEntry? xiangEntry;

  /// Cung chứa hướng nhà (mặt tiền) và cung chứa lưng nhà.
  PtPalaceStars? get facingPalace => palaces[compass.facing.palace];
  PtPalaceStars? get sittingPalace => palaces[compass.sitting.palace];
}
