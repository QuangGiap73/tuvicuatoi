import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// Một trong 8 hướng Du Niên Bát Trạch (Sinh Khí, Diên Niên, Thiên Y, Phục Vị,
/// Họa Hại, Lục Sát, Ngũ Quỷ, Tuyệt Mệnh) của gia chủ.
@immutable
class PtDuNien {
  const PtDuNien({
    required this.name,
    required this.isAuspicious,
    required this.rank,
    required this.starName,
    required this.starElement,
    required this.targetPalace,
    required this.direction,
    required this.summaryFriendly,
    required this.summaryClassical,
  });

  factory PtDuNien.fromJson(Map<String, dynamic> json) => PtDuNien(
    name: jsonString(json['duNien']),
    isAuspicious: jsonBool(json['isAuspicious']),
    rank: jsonInt(json['rank']),
    starName: jsonString(json['starName']),
    starElement: jsonString(json['starElement']),
    targetPalace: jsonString(json['targetPalace']),
    direction: jsonString(json['direction']),
    summaryFriendly: jsonString(json['summaryFriendly']),
    summaryClassical: jsonString(json['summaryClassical']),
  );

  /// Tên Du Niên, vd. "Sinh Khí".
  final String name;

  /// Hướng cát (4 hướng đầu theo [rank]) hay hung.
  final bool isAuspicious;

  /// Xếp hạng 1 (tốt nhất) … 8 (xấu nhất).
  final int rank;
  final String starName;
  final String starElement;

  /// Cung và hướng 8 phương mà Du Niên này rơi vào.
  final String targetPalace;
  final String direction;
  final String summaryFriendly;
  final String summaryClassical;
}

/// Cung Phi Bát Trạch của gia chủ (cắt năm theo Lập Xuân giờ Việt Nam).
@immutable
class PtCungPhi {
  const PtCungPhi({
    required this.solarYearInput,
    required this.menhLyYear,
    required this.canChiYear,
    required this.lapXuanVn,
    required this.lapXuanCutApplied,
    required this.gender,
    required this.cungPhiName,
    required this.cungPhiElement,
    required this.group,
    required this.duNienList,
    required this.duNienByPalace,
    this.kyCungNote,
  });

  factory PtCungPhi.fromJson(Map<String, dynamic> json) {
    final list = [
      for (final m in jsonMaps(json['duNienList'])) PtDuNien.fromJson(m),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    final byPalace = jsonMap(json['duNienByPalace']);
    return PtCungPhi(
      solarYearInput: jsonInt(json['solarYearInput']),
      menhLyYear: jsonInt(json['menhLyYear']),
      canChiYear: jsonString(json['canChiYear']),
      lapXuanVn: jsonString(json['lapXuanVn']),
      lapXuanCutApplied: jsonBool(json['lapXuanCutApplied']),
      gender: jsonString(json['gender']),
      cungPhiName: jsonString(json['cungPhiName']),
      cungPhiElement: jsonString(json['cungPhiElement']),
      group: jsonString(json['group']),
      kyCungNote: jsonStringOrNull(json['kyCungNote']),
      duNienList: list,
      // Ưu tiên bảng theo cung của máy chủ; thiếu thì dựng lại từ danh sách.
      duNienByPalace: {
        for (final d in list) d.targetPalace: d,
        for (final e in byPalace.entries)
          if (e.value is Map) e.key: PtDuNien.fromJson(jsonMap(e.value)),
      },
    );
  }

  /// Năm dương lịch gốc và năm mệnh sau khi cắt Lập Xuân (sinh trước Lập Xuân
  /// thì lùi một năm — [lapXuanCutApplied]).
  final int solarYearInput;
  final int menhLyYear;
  final String canChiYear;
  final String lapXuanVn;
  final bool lapXuanCutApplied;

  /// "nam" hoặc "nu".
  final String gender;

  /// Cung Phi (vd. "Càn"), hành và nhóm "Đông tứ mệnh" / "Tây tứ mệnh".
  final String cungPhiName;
  final String cungPhiElement;
  final String group;

  /// Ghi chú khi sao 5 quy về Khôn / Cấn (nếu có).
  final String? kyCungNote;

  /// 8 Du Niên sắp theo [PtDuNien.rank] và tra theo cung.
  final List<PtDuNien> duNienList;
  final Map<String, PtDuNien> duNienByPalace;

  /// Các hướng cát ("4 hướng hợp tuổi"), tốt nhất trước.
  List<PtDuNien> get goodDirections => [
    for (final d in duNienList)
      if (d.isAuspicious) d,
  ];
}
