import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_hexagram.dart';

/// Nạp Giáp của một hào: Can Chi, hành và Lục Thân.
@immutable
class KdNapGiap {
  const KdNapGiap({
    required this.position,
    required this.can,
    required this.chi,
    required this.element,
    required this.lucThan,
  });

  factory KdNapGiap.fromJson(Map<String, dynamic> json) => KdNapGiap(
    position: jsonInt(json['position']),
    can: jsonString(json['can']),
    chi: jsonString(json['chi']),
    element: jsonString(json['element']),
    lucThan: jsonString(json['lucThan']),
  );

  static KdNapGiap? tryParse(Object? raw) =>
      raw is Map ? KdNapGiap.fromJson(Map<String, dynamic>.from(raw)) : null;

  final int position;
  final String can;
  final String chi;
  final String element;

  /// Phụ Mẫu, Huynh Đệ, Tử Tôn, Thê Tài, Quan Quỷ.
  final String lucThan;

  /// "Phụ Mẫu Tuất Thổ".
  String get label => '$lucThan $chi $element';
}

/// Một hào trên **bảng Lục Hào** của bản quái (có hào động, Lục Thú, thần sát).
@immutable
class KdBoardLine {
  const KdBoardLine({
    required this.position,
    required this.value,
    required this.isYang,
    required this.isMoving,
    required this.lucThu,
    required this.ben,
    this.bian,
    this.phucThan,
    this.roleMarker,
    this.monthStrength = '',
    this.tsDay = '',
    this.tsMonth = '',
    this.thanSat = const [],
    this.isTuanKhong = false,
    this.isNguyetPha = false,
    this.isNhatXung = false,
    this.isAmDong = false,
    this.bianRelation,
    this.bianFull,
  });

  factory KdBoardLine.fromJson(Map<String, dynamic> json) => KdBoardLine(
    position: jsonInt(json['position']),
    value: jsonInt(json['value']),
    isYang: jsonInt(json['polarity']) == 1,
    isMoving: jsonBool(json['isMoving']),
    lucThu: jsonString(json['lucThu']),
    ben:
        KdNapGiap.tryParse(json['ben']) ??
        KdNapGiap.fromJson(const <String, dynamic>{}),
    bian: KdNapGiap.tryParse(json['bian']),
    phucThan: KdNapGiap.tryParse(json['phucThan']),
    roleMarker: jsonStringOrNull(json['roleMarker']),
    monthStrength: jsonString(json['monthStrength']),
    tsDay: jsonString(json['tsDay']),
    tsMonth: jsonString(json['tsMonth']),
    thanSat: jsonStrings(json['thanSat']),
    isTuanKhong: jsonBool(json['isTuanKhong']),
    isNguyetPha: jsonBool(json['isNguyetPha']),
    isNhatXung: jsonBool(json['isNhatXung']),
    isAmDong: jsonBool(json['isAmDong']),
    bianRelation: jsonStringOrNull(json['bianRelation']),
    bianFull: json['bianFull'] is Map
        ? KdSideLine.fromBianFull(jsonMap(json['bianFull']))
        : null,
  );

  final int position;

  /// Giá trị khi gieo: 6, 7, 8 hoặc 9.
  final int value;
  final bool isYang;
  final bool isMoving;

  /// Lục Thú: Thanh Long, Chu Tước, Câu Trần, Đằng Xà, Bạch Hổ, Huyền Vũ.
  final String lucThu;
  final KdNapGiap ben;

  /// Hào biến: chỉ có ở hào động.
  final KdNapGiap? bian;

  /// Phục Thần (khi quẻ thiếu một Lục Thân).
  final KdNapGiap? phucThan;

  /// "Thế" hoặc "Ứng"; `null` với các hào còn lại.
  final String? roleMarker;
  final String monthStrength;
  final String tsDay;
  final String tsMonth;
  final List<String> thanSat;
  final bool isTuanKhong;
  final bool isNguyetPha;
  final bool isNhatXung;
  final bool isAmDong;

  /// Quan hệ hào động với hào biến (`HOA_TIEN_THAN`, `HOA_THOAI_THAN`…).
  final String? bianRelation;

  /// Hào tương ứng của quẻ biến (có ở cả hào tĩnh), Lục Thân tính **theo cung
  /// của quẻ chủ**, kèm vượng suy và Trường Sinh.
  final KdSideLine? bianFull;
}

/// Một hào trên bảng Nạp Giáp của quẻ Hỗ / Biến hoặc bảng "tĩnh" của chi tiết quẻ.
@immutable
class KdSideLine {
  const KdSideLine({
    required this.position,
    required this.isYang,
    required this.entry,
    this.roleMarker,
    this.phucThan,
    this.monthStrength = '',
    this.tsDay = '',
    this.tsMonth = '',
    this.thanSat = const [],
    this.isTuanKhong = false,
  });

  factory KdSideLine.fromJson(Map<String, dynamic> json) => KdSideLine(
    position: jsonInt(json['position']),
    isYang: jsonInt(json['polarity']) == 1,
    entry:
        KdNapGiap.tryParse(json['entry']) ??
        KdNapGiap.fromJson(const <String, dynamic>{}),
    roleMarker: jsonStringOrNull(json['roleMarker']),
    phucThan: KdNapGiap.tryParse(json['phucThan']),
    monthStrength: jsonString(json['monthStrength']),
    tsDay: jsonString(json['tsDay']),
    tsMonth: jsonString(json['tsMonth']),
    thanSat: jsonStrings(json['thanSat']),
    isTuanKhong: jsonBool(json['isTuanKhong']),
  );

  /// `bianFull` của một hào: Can Chi, Lục Thân… nằm ngay trên chính đối tượng.
  factory KdSideLine.fromBianFull(Map<String, dynamic> json) => KdSideLine(
    position: jsonInt(json['position']),
    isYang: jsonInt(json['polarity']) == 1,
    entry: KdNapGiap.fromJson(json),
    monthStrength: jsonString(json['monthStrength']),
    tsDay: jsonString(json['tsDay']),
    tsMonth: jsonString(json['tsMonth']),
    thanSat: jsonStrings(json['thanSat']),
    isTuanKhong: jsonBool(json['isTuanKhong']),
  );

  final int position;
  final bool isYang;
  final KdNapGiap entry;
  final String? roleMarker;
  final KdNapGiap? phucThan;
  final String monthStrength;
  final String tsDay;
  final String tsMonth;
  final List<String> thanSat;
  final bool isTuanKhong;
}

/// Bảng Nạp Giáp của một quẻ (Hỗ, Biến, hoặc quẻ tĩnh trong thư viện).
@immutable
class KdBoardSide {
  const KdBoardSide({
    required this.lines,
    this.hexagramId,
    this.bits,
    this.palace,
    this.quaiThanChi = '',
    this.missingLucThan = const [],
  });

  factory KdBoardSide.fromJson(Map<String, dynamic> json) {
    final hexagram = jsonMap(json['hexagram']);
    final palace = json['palace'];
    return KdBoardSide(
      hexagramId: jsonIntOrNull(json['hexagramId'] ?? hexagram['id']),
      bits: jsonStringOrNull(json['bits'] ?? hexagram['bits']),
      palace: palace is Map
          ? KdPalaceInfo.fromJson(Map<String, dynamic>.from(palace))
          : null,
      quaiThanChi: jsonString(json['quaiThanChi']),
      missingLucThan: jsonStrings(json['missingLucThan']),
      lines: [for (final l in jsonMaps(json['lines'])) KdSideLine.fromJson(l)],
    );
  }

  static KdBoardSide? tryParse(Object? raw) =>
      raw is Map ? KdBoardSide.fromJson(Map<String, dynamic>.from(raw)) : null;

  final int? hexagramId;
  final String? bits;
  final KdPalaceInfo? palace;

  /// Địa chi của quái thân.
  final String quaiThanChi;

  /// Lục Thân vắng mặt (cần Phục Thần).
  final List<String> missingLucThan;
  final List<KdSideLine> lines;
}
