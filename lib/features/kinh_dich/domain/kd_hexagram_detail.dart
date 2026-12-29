import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_board.dart';
import 'kd_hexagram.dart';

/// Các quẻ liên quan của một quẻ (số thứ tự Văn Vương).
@immutable
class KdRelatedIds {
  const KdRelatedIds({this.ho, this.thac, this.tong});

  factory KdRelatedIds.fromJson(Map<String, dynamic> json) => KdRelatedIds(
    ho: jsonIntOrNull(json['ho']),
    thac: jsonIntOrNull(json['thac']),
    tong: jsonIntOrNull(json['tong']),
  );

  final int? ho;
  final int? thac;
  final int? tong;
}

/// Kinh văn của một quẻ: Quái từ, Thoán, Đại Tượng, 6 Hào từ. Dùng cho màn chi
/// tiết quẻ và cho phần `content` của lá quẻ vừa gieo (cùng một hình dạng).
@immutable
class KdHexagramDetail {
  const KdHexagramDetail({
    required this.hexagram,
    this.guaci = '',
    this.guaciTranslation = '',
    this.tuanci = '',
    this.daxiang = '',
    this.overview = '',
    this.lines = const [],
    this.yong,
    this.staticNapGiap,
    this.related = const KdRelatedIds(),
    this.raw = const {},
  });

  factory KdHexagramDetail.fromJson(Map<String, dynamic> json) {
    final yong = json['yong'];
    return KdHexagramDetail(
      hexagram: KdHexagram.fromJson(json),
      guaci: jsonString(json['guaci']),
      guaciTranslation: jsonString(json['guaciTranslation']),
      tuanci: jsonString(json['tuanci']),
      daxiang: jsonString(json['daxiang']),
      overview: jsonString(json['overview']),
      lines: [for (final l in jsonMaps(json['lines'])) KdYao.fromJson(l)],
      yong: yong is Map
          ? KdYao.fromJson(Map<String, dynamic>.from(yong))
          : null,
      staticNapGiap: KdBoardSide.tryParse(json['staticNapGiap']),
      related: KdRelatedIds.fromJson(jsonMap(json['relatedIds'])),
      raw: json,
    );
  }

  static KdHexagramDetail? tryParse(Object? raw) => raw is Map
      ? KdHexagramDetail.fromJson(Map<String, dynamic>.from(raw))
      : null;

  final KdHexagram hexagram;

  /// Quái từ và bản dịch.
  final String guaci;
  final String guaciTranslation;

  /// Thoán truyện và Đại Tượng.
  final String tuanci;
  final String daxiang;

  /// Lời tóm ý dễ hiểu.
  final String overview;

  /// Sáu hào từ, hào 1 trước.
  final List<KdYao> lines;

  /// Dụng Cửu / Dụng Lục (chỉ quẻ 1 và 2).
  final KdYao? yong;

  /// Bảng Nạp Giáp của quẻ khi tĩnh (chỉ có ở API chi tiết quẻ).
  final KdBoardSide? staticNapGiap;
  final KdRelatedIds related;

  /// Dữ liệu gốc của máy chủ, để lưu quẻ trên máy cho lần mở sau.
  final Map<String, dynamic> raw;

  KdYao? line(int position) {
    for (final l in lines) {
      if (l.position == position) return l;
    }
    return null;
  }
}
