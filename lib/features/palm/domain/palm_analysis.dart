import 'package:flutter/foundation.dart';

import 'palm_enums.dart';
import 'palm_json.dart';

/// Kết quả tải ảnh: ảnh đã được kiểm tra độ nét và cắt vùng lòng bàn tay.
@immutable
class PalmUpload {
  const PalmUpload({
    required this.scanId,
    required this.isValidPalm,
    this.sharpness,
    this.detectedHand,
    this.roiImageUrl,
    this.rawImageUrl,
  });

  factory PalmUpload.fromJson(Map<String, dynamic> json) => PalmUpload(
    scanId: jsonString(json['scan_id']),
    isValidPalm: jsonBool(json['is_valid_palm'], true),
    sharpness: json['sharpness_score'] == null
        ? null
        : jsonDouble(json['sharpness_score']),
    detectedHand: PalmHand.tryParse(json['detected_hand']),
    roiImageUrl: resolvePalmMediaUrl(
      json['roi_image_url'] ?? json['image_url'],
    ),
    rawImageUrl: resolvePalmMediaUrl(json['raw_image_url']),
  );

  final String scanId;
  final bool isValidPalm;
  final double? sharpness;

  /// Tay máy chủ nhận ra trong ảnh (có thể khác tay người dùng chọn).
  final PalmHand? detectedHand;
  final String? roiImageUrl;
  final String? rawImageUrl;
}

/// Toạ độ điểm trên đường chỉ tay, tính bằng pixel của ảnh ROI 512×512.
@immutable
class PalmPoint {
  const PalmPoint(this.x, this.y);

  final double x;
  final double y;
}

enum PalmLineCode {
  life('LIFE', 'Sinh Đạo'),
  head('HEAD', 'Trí Đạo'),
  heart('HEART', 'Tâm Đạo'),
  fate('FATE', 'Định Mệnh'),
  other('', '');

  const PalmLineCode(this.apiValue, this.shortName);

  final String apiValue;
  final String shortName;

  static PalmLineCode parse(String value) {
    for (final code in values) {
      if (code.apiValue.isNotEmpty && code.apiValue == value.toUpperCase()) {
        return code;
      }
    }
    return other;
  }
}

/// Một trong bốn đường chỉ tay chính.
@immutable
class PalmLine {
  const PalmLine({
    required this.code,
    required this.name,
    required this.argb,
    required this.confidence,
    required this.lengthCategory,
    required this.meaning,
    required this.points,
  });

  factory PalmLine.fromJson(Map<String, dynamic> json) => PalmLine(
    code: PalmLineCode.parse(jsonString(json['line_code'])),
    name: jsonString(json['vietnamese_name']),
    argb: parseHexColor(jsonString(json['hex_color'])),
    confidence: jsonDouble(json['confidence_score']),
    lengthCategory: jsonString(json['length_category']),
    meaning: jsonString(json['meaning_summary']),
    points: [
      for (final p in jsonMaps(json['polyline_points']))
        PalmPoint(jsonDouble(p['x']), jsonDouble(p['y'])),
    ],
  );

  final PalmLineCode code;
  final String name;

  /// Màu ARGB (đã gồm độ đục), mặc định vàng nếu máy chủ không gửi màu.
  final int argb;
  final double confidence;
  final String lengthCategory;
  final String meaning;
  final List<PalmPoint> points;
}

/// `#RRGGBB` → `0xFFRRGGBB`; sai định dạng thì dùng màu vàng của Định Mệnh.
int parseHexColor(String hex) {
  final clean = hex.replaceFirst('#', '');
  final value = clean.length == 6 ? int.tryParse(clean, radix: 16) : null;
  return 0xFF000000 | (value ?? 0xFFD700);
}

/// Tướng quý: Chữ M, Chữ Nhất, Chữ X...
@immutable
class PalmFormation {
  const PalmFormation({
    required this.code,
    required this.name,
    required this.description,
    required this.confidence,
  });

  factory PalmFormation.fromJson(Map<String, dynamic> json) => PalmFormation(
    code: jsonString(json['code']),
    name: jsonString(json['name']),
    description: jsonString(json['description']),
    confidence: jsonDouble(json['confidence']),
  );

  final String code;
  final String name;
  final String description;
  final double confidence;
}

/// Điểm 0–100 của một trụ trong Tam Tài.
@immutable
class PalmPillarScore {
  const PalmPillarScore({
    required this.line,
    required this.name,
    required this.score,
    required this.status,
  });

  final PalmLineCode line;
  final String name;
  final int score;
  final String status;
}

@immutable
class PalmTamTai {
  const PalmTamTai({required this.pillars, required this.harmony});

  static const empty = PalmTamTai(pillars: [], harmony: 0);

  /// Khóa của máy chủ khác với `line_code`, nối cố định theo thứ tự hiển thị.
  static const _keys = {
    'dia_dao': PalmLineCode.life,
    'nhan_dao': PalmLineCode.head,
    'thien_dao': PalmLineCode.heart,
    'menh_dao': PalmLineCode.fate,
  };

  factory PalmTamTai.fromJson(Map<String, dynamic> json) => PalmTamTai(
    pillars: [
      for (final entry in _keys.entries)
        if (json[entry.key] is Map)
          PalmPillarScore(
            line: entry.value,
            name: jsonString(jsonMap(json[entry.key])['name']),
            score: jsonInt(jsonMap(json[entry.key])['score']).clamp(0, 100),
            status: jsonString(jsonMap(json[entry.key])['status']),
          ),
    ],
    harmony: jsonInt(json['overall_harmony_score']).clamp(0, 100),
  );

  final List<PalmPillarScore> pillars;
  final int harmony;
}

/// Dáng bàn tay (ngũ hành, tỷ lệ ngón và lòng bàn tay).
@immutable
class PalmHandShape {
  const PalmHandShape({
    required this.elementName,
    required this.element,
    required this.palmRatio,
    required this.fingerRatio,
  });

  factory PalmHandShape.fromJson(Map<String, dynamic> json) => PalmHandShape(
    elementName: jsonString(json['element_name_vi']),
    element: jsonString(json['element']),
    palmRatio: jsonDouble(json['palm_ratio']),
    fingerRatio: jsonDouble(json['finger_ratio']),
  );

  static const empty = PalmHandShape(
    elementName: '',
    element: '',
    palmRatio: 0,
    fingerRatio: 0,
  );

  final String elementName;
  final String element;
  final double palmRatio;
  final double fingerRatio;
}

/// Kết quả phân tích đường nét (`analyze` hoặc `analysis_data` của lần quét).
@immutable
class PalmAnalysis {
  const PalmAnalysis({
    required this.scanId,
    required this.handTypeLabel,
    required this.explanationRule,
    required this.summaryTitle,
    required this.lines,
    required this.formations,
    required this.tamTai,
    required this.handShape,
    required this.confidence,
    this.neonImageUrl,
    this.roiImageUrl,
  });

  factory PalmAnalysis.fromJson(Map<String, dynamic> json) {
    final detail = jsonMaps(
      json['formations_detail'],
    ).map(PalmFormation.fromJson).where((f) => f.name.isNotEmpty).toList();
    return PalmAnalysis(
      scanId: jsonString(json['scan_id']),
      handTypeLabel: jsonString(json['hand_type_label']),
      explanationRule: jsonString(json['explanation_rule']),
      summaryTitle: jsonString(json['summary_title']),
      lines: jsonMaps(json['lines_detected']).map(PalmLine.fromJson).toList(),
      // Chi tiết thiếu thì dùng tên trong `special_formations`.
      formations: detail.isNotEmpty
          ? detail
          : [
              for (final name in jsonStrings(json['special_formations']))
                PalmFormation(
                  code: '',
                  name: name,
                  description: '',
                  confidence: 0,
                ),
            ],
      tamTai: json['tam_tai_metrics'] is Map
          ? PalmTamTai.fromJson(jsonMap(json['tam_tai_metrics']))
          : PalmTamTai.empty,
      handShape: json['hand_shape_metrics'] is Map
          ? PalmHandShape.fromJson(jsonMap(json['hand_shape_metrics']))
          : PalmHandShape.empty,
      confidence: jsonDouble(json['overall_confidence']),
      neonImageUrl: resolvePalmMediaUrl(json['neon_image_url']),
      roiImageUrl: resolvePalmMediaUrl(json['roi_image_url']),
    );
  }

  final String scanId;
  final String handTypeLabel;
  final String explanationRule;
  final String summaryTitle;
  final List<PalmLine> lines;
  final List<PalmFormation> formations;
  final PalmTamTai tamTai;
  final PalmHandShape handShape;
  final double confidence;
  final String? neonImageUrl;
  final String? roiImageUrl;

  PalmLine? line(PalmLineCode code) {
    for (final l in lines) {
      if (l.code == code) return l;
    }
    return null;
  }
}
