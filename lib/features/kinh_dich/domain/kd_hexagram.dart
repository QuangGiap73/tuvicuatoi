import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_bits.dart';
import 'kd_trigram.dart';

/// Cung (Bát Cung) và vị trí Thế/Ứng của một quẻ.
@immutable
class KdPalaceInfo {
  const KdPalaceInfo({
    required this.trigram,
    required this.name,
    required this.element,
    required this.position,
    required this.shiLine,
    required this.yingLine,
    this.isLucXung = false,
    this.isLucHop = false,
  });

  factory KdPalaceInfo.fromJson(Map<String, dynamic> json) => KdPalaceInfo(
    trigram: jsonInt(json['palaceTrigram']),
    name: jsonString(json['palaceName']),
    element: jsonString(json['palaceElement']),
    position: jsonString(json['position']),
    shiLine: jsonInt(json['shiLine']),
    yingLine: jsonInt(json['yingLine']),
    isLucXung: jsonBool(json['isLucXung']),
    isLucHop: jsonBool(json['isLucHop']),
  );

  Map<String, Object> toJson() => {
    'palaceTrigram': trigram,
    'palaceName': name,
    'palaceElement': element,
    'position': position,
    'shiLine': shiLine,
    'yingLine': yingLine,
    'isLucXung': isLucXung,
    'isLucHop': isLucHop,
  };

  final int trigram;
  final String name;
  final String element;

  /// "Bản cung", "Nhất thế", "Quy hồn"…
  final String position;
  final int shiLine;
  final int yingLine;
  final bool isLucXung;
  final bool isLucHop;
}

/// Một quẻ trong Thư viện 64 quẻ (hoặc phần đầu của lá quẻ).
@immutable
class KdHexagram {
  const KdHexagram({
    required this.id,
    required this.bits,
    required this.hanVietName,
    this.unicode = '',
    this.hanzi = '',
    this.shortName = '',
    this.pureVietnameseName = '',
    this.upperTrigram = 0,
    this.lowerTrigram = 0,
    this.palace,
    this.motto = '',
    this.imagery = '',
  });

  factory KdHexagram.fromJson(Map<String, dynamic> json) {
    final palace = json['palace'];
    return KdHexagram(
      id: jsonInt(json['id']),
      bits: jsonString(json['bits']),
      hanVietName: jsonString(json['hanVietName']),
      unicode: jsonString(json['unicode']),
      hanzi: jsonString(json['hanzi']),
      shortName: jsonString(json['shortName']),
      pureVietnameseName: jsonString(json['pureVietnameseName']),
      upperTrigram: jsonInt(json['upperTrigram']),
      lowerTrigram: jsonInt(json['lowerTrigram']),
      palace: palace is Map
          ? KdPalaceInfo.fromJson(Map<String, dynamic>.from(palace))
          : null,
      motto: jsonString(json['motto']),
      imagery: jsonString(json['imagery']),
    );
  }

  /// Số thứ tự Văn Vương (1..64).
  final int id;

  /// 6 hào, hào 1 ở đầu chuỗi (xem [KdBits]).
  final String bits;
  final String hanVietName;

  /// Tên quẻ chia dòng theo nghĩa: hai quái (thượng, hạ) một dòng, tên riêng của
  /// quẻ dòng dưới ("Thủy Hỏa" / "Ký Tế"). Tên hai chữ ("Thuần Càn") giữ một dòng.
  List<String> get nameLines {
    final words = hanVietName.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length < 3) return [hanVietName];
    return [words.take(2).join(' '), words.skip(2).join(' ')];
  }

  final String unicode;
  final String hanzi;
  final String shortName;
  final String pureVietnameseName;
  final int upperTrigram;
  final int lowerTrigram;

  /// Có trong danh sách/chi tiết quẻ; lá quẻ vừa gieo thì lấy từ bảng Lục Hào.
  final KdPalaceInfo? palace;
  final String motto;
  final String imagery;

  /// Để lưu 64 quẻ trên máy; đọc lại bằng [KdHexagram.fromJson].
  Map<String, Object> toJson() => {
    'id': id,
    'bits': bits,
    'hanVietName': hanVietName,
    'unicode': unicode,
    'hanzi': hanzi,
    'shortName': shortName,
    'pureVietnameseName': pureVietnameseName,
    'upperTrigram': upperTrigram,
    'lowerTrigram': lowerTrigram,
    if (palace != null) 'palace': palace!.toJson(),
    'motto': motto,
    'imagery': imagery,
  };

  bool get hasValidBits => KdBits.isValid(bits);
  KdTrigram? get upper => KdTrigram.byId(upperTrigram);
  KdTrigram? get lower => KdTrigram.byId(lowerTrigram);

  /// "Thượng Ly · Hạ Càn".
  String get trigramLabel =>
      'Thượng ${upper?.name ?? '?'} · Hạ ${lower?.name ?? '?'}';
}

/// Hào từ của một quẻ (Chu Dịch).
@immutable
class KdYao {
  const KdYao({
    required this.position,
    required this.label,
    required this.isYang,
    required this.yaoci,
    this.translation = '',
    this.xiaoxiang = '',
    this.meaning = '',
  });

  factory KdYao.fromJson(Map<String, dynamic> json) => KdYao(
    position: jsonInt(json['position']),
    label: jsonString(json['label']),
    isYang: jsonInt(json['polarity']) == 1,
    yaoci: jsonString(json['yaoci'], jsonString(json['text'])),
    translation: jsonString(json['translation']),
    xiaoxiang: jsonString(json['xiaoxiang']),
    meaning: jsonString(json['meaning']),
  );

  /// 1..6; Dụng Cửu / Dụng Lục (quẻ 1 và 2) có vị trí 0.
  final int position;

  /// "Sơ Cửu", "Cửu Nhị"…
  final String label;
  final bool isYang;
  final String yaoci;
  final String translation;
  final String xiaoxiang;
  final String meaning;
}
