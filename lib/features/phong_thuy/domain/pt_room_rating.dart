import 'package:flutter/foundation.dart';

import 'pt_analysis.dart';
import 'pt_compass.dart';
import 'pt_format.dart';
import 'pt_room_meta.dart';
import 'pt_stars.dart';

/// Xếp loại một phòng.
enum PtRating {
  ratTot('RAT_TOT', 'Rất tốt'),
  khaOn('KHA_ON', 'Khá ổn'),
  nenDieuChinh('NEN_DIEU_CHINH', 'Nên điều chỉnh');

  const PtRating(this.api, this.label);

  final String api;
  final String label;

  static PtRating? parse(String? api) {
    for (final r in values) {
      if (r.api == api) return r;
    }
    return null;
  }
}

/// Gợi ý xoay phòng / đồ đạc về hướng cát gần nhất.
@immutable
class PtRotationSuggestion {
  const PtRotationSuggestion({
    required this.direction,
    required this.palace,
    required this.centerDeg,
    required this.deltaDeg,
    required this.absDeltaDeg,
  });

  /// Hướng 8 phương ("Tây Nam"), cung ("Khôn") và độ ở tâm hướng đó.
  final String direction;
  final String palace;
  final int centerDeg;

  /// Độ lệch có dấu (dương = về bên phải) và giá trị tuyệt đối làm tròn.
  final double deltaDeg;
  final int absDeltaDeg;

  String get turnSide => deltaDeg >= 0 ? 'phải' : 'trái';

  /// Câu gợi ý: lệch ≤ 10° thì "chỉnh nhẹ", còn lại "xoay sang …".
  String get label => absDeltaDeg <= 10
      ? 'Chỉnh nhẹ hướng về phía $direction (~$centerDeg°)'
      : 'Xoay sang $direction (~$centerDeg°, lệch khoảng $absDeltaDeg° về bên $turnSide)';
}

/// Kết quả đánh giá một phòng đã đo.
@immutable
class PtRoomEvaluation {
  const PtRoomEvaluation({
    required this.roomType,
    required this.degree,
    required this.reading,
    required this.palace,
    required this.rating,
    required this.stars,
    required this.hasBrightStars,
    required this.hasHeavyEarthSat,
    required this.annualYear,
    required this.van,
    this.duNien,
    this.rotation,
    this.ownerCungPhi,
    this.ownerGroup,
  });

  final PtRoomType roomType;
  final double degree;

  /// Đọc la bàn tại góc đo (Sơn, hướng …) và cung chứa góc đó.
  final PtCompassReading reading;
  final PtPalaceStars palace;
  final PtRating rating;

  /// Du Niên của cung đối với gia chủ; null khi chưa nhập ngày sinh.
  final PtDuNien? duNien;

  /// Gợi ý xoay; chỉ có khi đã có gia chủ và phòng cần chỉnh / không hợp tuổi.
  final PtRotationSuggestion? rotation;
  final PtPalaceStars stars;

  /// Có sao sáng (đương vận / vận kế; bàn làm việc còn tính cặp 1–4).
  final bool hasBrightStars;

  /// Có Ngũ Hoàng (số 5) ở Sơn, Hướng hoặc Lưu niên.
  final bool hasHeavyEarthSat;
  final int annualYear;
  final int van;
  final String? ownerCungPhi;
  final String? ownerGroup;

  PtRoomMeta get meta => roomType.meta;

  /// Hợp tuổi gia chủ; null khi chưa biết tuổi.
  bool? get isCompatibleWithAge => duNien?.isAuspicious;

  String get directionName => reading.facing.direction;

  /// Tiêu đề kết quả, vd. "Phòng bếp hướng Tây Nam rất thuận lợi".
  String get headline {
    final name = meta.name;
    return switch (rating) {
      PtRating.ratTot => '$name hướng $directionName rất thuận lợi',
      PtRating.khaOn => '$name hướng $directionName ở mức khá ổn',
      PtRating.nenDieuChinh => '$name hướng $directionName nên cân chỉnh nhẹ',
    };
  }

  String get _lead =>
      '${meta.directionMeaning} về phía $directionName (${ptFormatDeg(reading.normalizedDeg)}°)';

  /// Lời giải thích dễ hiểu (chế độ Phổ thông).
  String get friendlySummary {
    final fit = isCompatibleWithAge;
    if (fit == true) {
      return hasHeavyEarthSat
          ? '$_lead hợp tuổi bạn. Năm $annualYear khu vực này cần thêm sự gọn gàng và yên tĩnh để giữ trọn sự dễ chịu.'
          : '$_lead hợp tuổi bạn và có luồng khí ổn định, hỗ trợ rất tốt cho sinh hoạt hàng ngày.';
    }
    if (fit == false) {
      return hasBrightStars
          ? '$_lead đang đón ánh sáng và dòng khí khá sáng của ngôi nhà, nhưng chưa thuộc 4 hướng hợp tuổi bạn. Bạn có thể xoay nhẹ hoặc điều hòa nội thất cho êm hơn.'
          : '$_lead chưa thuộc 4 hướng hợp tuổi bạn. Không cần lo lắng hay đập sửa lớn, chỉ cần xoay nhẹ góc kê hoặc áp dụng vài cách điều hòa đơn giản bên dưới.';
    }
    return hasBrightStars
        ? '$_lead đón nguồn sáng khí khá tốt. Bạn nên nhập thêm ngày sinh ở mục đầu để xem góc này có hợp tuổi riêng của bạn hay không.'
        : '$_lead hiện ở mức ổn định. Hãy nhập thêm ngày sinh để hệ thống đối chiếu chi tiết hơn theo tuổi bạn.';
  }

  /// Mẹo bố trí: phòng "Rất tốt" thì giữ nếp, còn lại là cách chỉnh nhẹ.
  List<String> get tips {
    if (rating == PtRating.ratTot) return meta.goodTips;
    final out = <String>[];
    final rotate = meta.rotateTip;
    if (rotation != null &&
        rotate != null &&
        roomType != PtRoomType.livingRoom) {
      out.add(rotate.replaceFirst('{rotation}', rotation!.label));
    }
    if (roomType == PtRoomType.livingRoom) {
      if (hasHeavyEarthSat) out.add(ptCalmTip);
      out.addAll(meta.adjustTips);
    } else {
      if (meta.adjustTips.isNotEmpty) out.add(meta.adjustTips[0]);
      if (hasHeavyEarthSat) {
        out.add(ptCalmTip);
      } else if (meta.adjustTips.length > 1) {
        out.add(meta.adjustTips[1]);
      }
    }
    return out;
  }

  /// Tóm tắt học thuật (chế độ Chuyên sâu).
  String get researcherSummary {
    final m = reading.facing;
    final bat = duNien != null && ownerCungPhi != null && ownerGroup != null
        ? 'Bát Trạch ($ownerCungPhi - $ownerGroup): ${duNien!.name} (${duNien!.isAuspicious ? 'Cát' : 'Hung'}).'
        : 'Chưa nhập ngày sinh gia chủ để phối Bát Trạch.';
    final annual = palace.annualStar != null
        ? 'Lưu niên $annualYear: Sao ${palace.annualStar} (${ptStarShortName(palace.annualStar!)}).'
        : '';
    return '${meta.name} đo ${ptFormatDeg(reading.normalizedDeg)}° · Sơn ${m.name} (${m.element}, ${m.yuanLong} Nguyên Long) · Cung ${palace.palace} (${m.direction}). $bat Huyền Không Vận $van: Sơn ${palace.shanStar} · Vận ${palace.vanStar} · Hướng ${palace.xiangStar}. $annual'
        .trim();
  }
}

/// Hướng cát gần nhất với độ [degree] trong các Du Niên cát của [cungPhi].
/// Null nếu không có hướng cát.
PtRotationSuggestion? ptNearestAuspicious(double degree, PtCungPhi cungPhi) {
  PtRotationSuggestion? best;
  var bestRank = 99;
  for (final d in cungPhi.duNienList) {
    if (!d.isAuspicious) continue;
    final center = ptPalaceCenterDeg[d.targetPalace];
    if (center == null) continue;
    final delta = _round1(((center - degree + 540) % 360) - 180);
    final abs = delta.abs();
    if (best == null ||
        abs < best.deltaDeg.abs() ||
        (abs == best.deltaDeg.abs() && d.rank < bestRank)) {
      best = PtRotationSuggestion(
        direction: d.direction,
        palace: d.targetPalace,
        centerDeg: center,
        deltaDeg: delta,
        absDeltaDeg: abs.round(),
      );
      bestRank = d.rank;
    }
  }
  return best;
}

/// Đánh giá một phòng theo số đo [degree] và kết quả phân tích [analysis].
/// Chạy **tại chỗ** (không mạng), công thức của bản web:
/// - cung của phòng = cung của Sơn chứa độ đo;
/// - "sao sáng": Sơn hoặc Hướng tinh trùng số Vận hoặc Vận kế (`van % 9 + 1`);
///   bàn làm việc còn tính cặp sao 1 và 4;
/// - "sát nặng": Ngũ Hoàng (số 5) ở Sơn, Hướng hoặc Lưu niên;
/// - "hợp tuổi": Du Niên của cung là cát (chỉ khi đã nhập ngày sinh).
/// Trả null khi tinh bàn thiếu cung (dữ liệu lỗi).
PtRoomEvaluation? ptEvaluateRoom({
  required PtRoomType roomType,
  required double degree,
  required PtAnalysis analysis,
}) {
  final reading = PtCompassReading.at(degree);
  final hk = analysis.huyenKhong;
  final palace = hk.palaces[reading.facing.palace];
  if (palace == null) return null;
  final cung = analysis.cungPhi;
  final duNien = cung?.duNienByPalace[reading.facing.palace];
  final van = hk.van;
  final next = van % 9 + 1;
  final active = palace.activeStars;

  final bright =
      palace.shanStar == van ||
      palace.xiangStar == van ||
      palace.shanStar == next ||
      palace.xiangStar == next ||
      (roomType == PtRoomType.workspace &&
          active.contains(4) &&
          active.contains(1));
  final heavy =
      palace.annualStar == 5 || palace.shanStar == 5 || palace.xiangStar == 5;
  final fit = duNien?.isAuspicious;

  final PtRating rating;
  if (fit == null) {
    rating = bright && !heavy
        ? PtRating.ratTot
        : heavy
        ? PtRating.nenDieuChinh
        : PtRating.khaOn;
  } else if (roomType == PtRoomType.livingRoom) {
    rating = fit && !heavy
        ? PtRating.ratTot
        : (!fit && heavy) || (!fit && !bright)
        ? PtRating.nenDieuChinh
        : PtRating.khaOn;
  } else if (roomType == PtRoomType.workspace) {
    rating = fit && !heavy
        ? PtRating.ratTot
        : (fit && heavy) || (!fit && bright && !heavy)
        ? PtRating.khaOn
        : PtRating.nenDieuChinh;
  } else {
    rating = fit && !heavy
        ? PtRating.ratTot
        : fit && heavy
        ? PtRating.khaOn
        : PtRating.nenDieuChinh;
  }

  final rotation =
      cung != null && (rating == PtRating.nenDieuChinh || fit == false)
      ? ptNearestAuspicious(reading.normalizedDeg, cung)
      : null;

  return PtRoomEvaluation(
    roomType: roomType,
    degree: reading.normalizedDeg,
    reading: reading,
    palace: palace,
    rating: rating,
    stars: palace,
    hasBrightStars: bright,
    hasHeavyEarthSat: heavy,
    annualYear: analysis.luuNien.solarYear,
    van: van,
    duNien: duNien,
    rotation: rotation,
    ownerCungPhi: cung?.cungPhiName,
    ownerGroup: cung?.group,
  );
}

double _round1(double v) => (v * 10 + 0.5).floorToDouble() / 10;
