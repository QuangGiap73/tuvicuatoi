import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

/// Phương vị một thần sát theo năm (Thái Tuế, Tuế Phá).
@immutable
class PtYearDirection {
  const PtYearDirection({required this.mountain, required this.direction});

  factory PtYearDirection.fromJson(Map<String, dynamic> json) =>
      PtYearDirection(
        mountain: jsonString(json['mountain'], jsonString(json['chi'])),
        direction: jsonString(json['direction']),
      );

  final String mountain;
  final String direction;
}

/// Tam Sát: một hướng và ba Sơn.
@immutable
class PtTamSat {
  const PtTamSat({required this.direction, required this.mountains});

  factory PtTamSat.fromJson(Map<String, dynamic> json) => PtTamSat(
    direction: jsonString(json['direction']),
    mountains: jsonStrings(json['mountains']),
  );

  final String direction;
  final List<String> mountains;
}

/// Phi tinh Lưu niên và các thần sát của một năm dương lịch.
@immutable
class PtLuuNien {
  const PtLuuNien({
    required this.solarYear,
    required this.canChiYear,
    required this.lapXuanVn,
    required this.centerStar,
    required this.centerStarLabel,
    required this.annualStars,
    required this.thaiTue,
    required this.tuePha,
    required this.tamSat,
    required this.nguHoangPalace,
    this.nhiHacPalace = '',
    this.cuuTuPalace = '',
    this.nhatBachPalace = '',
    this.tuLucPalace = '',
  });

  /// Đọc `data` của `GET luu-nien/{year}` hoặc `luuNien` trong `analyze`.
  factory PtLuuNien.fromJson(Map<String, dynamic> json) {
    final stars = jsonMap(json['annualStars']);
    return PtLuuNien(
      solarYear: jsonInt(json['solarYear']),
      canChiYear: jsonString(json['canChiYear']),
      lapXuanVn: jsonString(json['lapXuanVn']),
      centerStar: jsonInt(json['centerStar']),
      centerStarLabel: jsonString(json['centerStarLabel']),
      annualStars: {for (final e in stars.entries) e.key: jsonInt(e.value)},
      thaiTue: PtYearDirection.fromJson(jsonMap(json['thaiTue'])),
      tuePha: PtYearDirection.fromJson(jsonMap(json['tuePha'])),
      tamSat: PtTamSat.fromJson(jsonMap(json['tamSat'])),
      nguHoangPalace: jsonString(json['nguHoangPalace']),
      nhiHacPalace: jsonString(json['nhiHacPalace']),
      cuuTuPalace: jsonString(json['cuuTuPalace']),
      nhatBachPalace: jsonString(json['nhatBachPalace']),
      tuLucPalace: jsonString(json['tuLucPalace']),
    );
  }

  final int solarYear;

  /// Can chi của năm, vd. "Bính Ngọ"; mốc Lập Xuân giờ Việt Nam.
  final String canChiYear;
  final String lapXuanVn;

  /// Sao nhập trung cung và nhãn đọc được ("1 Nhất Bạch (Thủy)").
  final int centerStar;
  final String centerStarLabel;

  /// Sao Lưu niên của 9 cung (khóa là tên cung).
  final Map<String, int> annualStars;
  final PtYearDirection thaiTue;
  final PtYearDirection tuePha;
  final PtTamSat tamSat;

  /// Cung có Ngũ Hoàng, Nhị Hắc, Cửu Tử, Nhất Bạch, Tứ Lục năm đó.
  final String nguHoangPalace;
  final String nhiHacPalace;
  final String cuuTuPalace;
  final String nhatBachPalace;
  final String tuLucPalace;
}
