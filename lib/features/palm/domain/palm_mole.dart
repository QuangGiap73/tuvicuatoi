import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import 'palm_enums.dart';
import 'palm_json.dart';

/// Số nốt ruồi tối đa một lần phân tích (máy chủ cho tới 8; app giới hạn 5 để
/// ảnh không rối và bài luận giải đủ sâu cho từng nốt).
const palmMaxMoles = 5;

/// Sắc độ nốt ruồi (`tone`).
enum PalmMoleTone {
  redSon('red_son', 'Đỏ son', Color(0xFFE5484D)),
  blackGlossy('black_glossy', 'Đen bóng', Color(0xFF1B1411)),
  blackDull('black_dull', 'Đen mờ', Color(0xFF4B3F3A)),
  brownDark('brown_dark', 'Nâu đậm', Color(0xFF5E3A1C)),
  brownLight('brown_light', 'Nâu nhạt', Color(0xFFB07A45));

  const PalmMoleTone(this.apiValue, this.label, this.color);

  final String apiValue;
  final String label;
  final Color color;

  static PalmMoleTone parse(Object? value) {
    final text = '$value';
    for (final t in values) {
      if (t.apiValue == text) return t;
    }
    return blackGlossy;
  }
}

/// Nốt phẳng (chìm) hay nổi lồi.
enum PalmMoleElevation {
  flat('flat', 'Phẳng'),
  raised('raised', 'Nổi lồi');

  const PalmMoleElevation(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PalmMoleElevation parse(Object? value) =>
      '$value' == 'raised' ? raised : flat;
}

enum PalmMoleSize {
  small('SMALL', 'Nhỏ'),
  medium('MEDIUM', 'Vừa'),
  prominent('PROMINENT', 'Nổi bật');

  const PalmMoleSize(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PalmMoleSize parse(Object? value) {
    final text = '$value'.toUpperCase();
    for (final s in values) {
      if (s.apiValue == text) return s;
    }
    return medium;
  }
}

/// Khi nắm tay lại, nốt ruồi có bị giấu kín trong lòng tay không.
enum PalmMoleHidden {
  yes('yes', 'Có'),
  no('no', 'Không'),
  unknown('unknown', 'Không rõ');

  const PalmMoleHidden(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PalmMoleHidden parse(Object? value) {
    for (final h in values) {
      if (h.apiValue == '$value') return h;
    }
    return unknown;
  }
}

/// Một nốt ruồi do người dùng chấm. Toạ độ chuẩn hoá 0..1 trên ảnh vùng bàn
/// tay (ROI), gốc ở góc trên trái.
@immutable
class PalmMolePin {
  const PalmMolePin({
    required this.id,
    required this.x,
    required this.y,
    this.tone = PalmMoleTone.brownDark,
    this.elevation = PalmMoleElevation.flat,
    this.size = PalmMoleSize.small,
    this.hidden = PalmMoleHidden.unknown,
  });

  final String id;
  final double x;
  final double y;
  final PalmMoleTone tone;
  final PalmMoleElevation elevation;
  final PalmMoleSize size;
  final PalmMoleHidden hidden;

  PalmMolePin copyWith({
    double? x,
    double? y,
    PalmMoleTone? tone,
    PalmMoleElevation? elevation,
    PalmMoleSize? size,
    PalmMoleHidden? hidden,
  }) => PalmMolePin(
    id: id,
    x: x ?? this.x,
    y: y ?? this.y,
    tone: tone ?? this.tone,
    elevation: elevation ?? this.elevation,
    size: size ?? this.size,
    hidden: hidden ?? this.hidden,
  );

  /// "Nâu đậm · Phẳng · Nhỏ".
  String get summary => '${tone.label} · ${elevation.label} · ${size.label}';

  /// Mặt bàn tay luôn là lòng bàn tay (ảnh ROI chụp lòng bàn tay).
  Map<String, Object?> toJson({PalmHand? hand}) => {
    'mole_id': id,
    'x': double.parse(x.toStringAsFixed(4)),
    'y': double.parse(y.toStringAsFixed(4)),
    'tone': tone.apiValue,
    'elevation': elevation.apiValue,
    'size': size.apiValue,
    'fist_hidden': hidden.apiValue,
    'surface': 'palmar',
    'image_space': 'roi',
    'hand_side': ?hand?.apiValue,
  };

  /// Dựng lại nốt từ kết quả đã lưu (để mở lại màn chấm với đúng các ghim).
  factory PalmMolePin.fromItem(PalmMoleItem item) => PalmMolePin(
    id: item.moleId,
    x: item.x.clamp(0.0, 1.0),
    y: item.y.clamp(0.0, 1.0),
    tone: item.tone,
    elevation: item.elevation,
    size: item.size,
    hidden: item.hidden,
  );
}

/// Một nốt đã được luận giải.
@immutable
class PalmMoleItem {
  const PalmMoleItem({
    required this.moleId,
    required this.x,
    required this.y,
    required this.tone,
    required this.elevation,
    required this.size,
    required this.hidden,
    required this.zoneName,
    required this.classicTitle,
    required this.badge,
    required this.tier,
    required this.summary,
    required this.explanation,
    required this.strengths,
    required this.characterInsight,
    required this.careerInsight,
    required this.loveInsight,
    required this.lineNote,
    required this.onLineLabel,
    required this.practicalTip,
    required this.gentleReminder,
    required this.cultivation,
    required this.isLocked,
  });

  factory PalmMoleItem.fromJson(Map<String, dynamic> json) => PalmMoleItem(
    moleId: jsonString(json['mole_id'], 'mole_${jsonInt(json['index'])}'),
    x: jsonDouble(json['x']),
    y: jsonDouble(json['y']),
    tone: PalmMoleTone.parse(json['tone_id']),
    elevation: PalmMoleElevation.parse(json['elevation']),
    size: PalmMoleSize.parse(json['size']),
    hidden: PalmMoleHidden.parse(json['fist_hidden']),
    zoneName: jsonString(
      json['zone_name'],
      jsonString(json['anatomical_hint']),
    ),
    classicTitle: jsonString(json['classic_title']),
    badge: jsonString(json['badge_label']),
    tier: jsonString(json['auspicious_tier']),
    summary: jsonString(json['summary_short']),
    explanation: jsonString(json['explanation_plain']),
    strengths: jsonStrings(json['strengths']),
    characterInsight: jsonString(json['character_insight']),
    careerInsight: jsonString(json['career_wealth_insight']),
    loveInsight: jsonString(json['love_family_insight']),
    lineNote: jsonString(json['line_interaction_note']),
    onLineLabel: jsonString(json['on_palm_line_label']),
    practicalTip: jsonString(json['practical_tip']),
    gentleReminder: jsonString(json['gentle_reminder']),
    cultivation: jsonString(json['cultivation_advice']),
    isLocked: jsonBool(json['is_locked']),
  );

  final String moleId;
  final double x;
  final double y;
  final PalmMoleTone tone;
  final PalmMoleElevation elevation;
  final PalmMoleSize size;
  final PalmMoleHidden hidden;

  /// "Gò Kim Tinh".
  final String zoneName;

  /// Tên theo sách cổ.
  final String classicTitle;

  /// Nhãn hiển thị mức tốt/xấu do máy chủ đặt ("Cát", "Cần lưu ý"...).
  final String badge;
  final String tier;
  final String summary;
  final String explanation;
  final List<String> strengths;
  final String characterInsight;
  final String careerInsight;
  final String loveInsight;
  final String lineNote;
  final String onLineLabel;
  final String practicalTip;
  final String gentleReminder;
  final String cultivation;
  final bool isLocked;

  /// Tên vùng ngắn: phần trước dấu "(" ("Gò Thủy Tinh").
  String get zoneTitle {
    final i = zoneName.indexOf('(');
    return (i < 0 ? zoneName : zoneName.substring(0, i)).trim();
  }

  /// Phần giải thích vị trí trong ngoặc ("phần thịt ngay dưới gốc ngón út");
  /// máy chủ đặt cả hai trong một chuỗi dài.
  String get zoneDetail {
    final i = zoneName.indexOf('(');
    if (i < 0) return '';
    final rest = zoneName.substring(i + 1).trim();
    return (rest.endsWith(')') ? rest.substring(0, rest.length - 1) : rest)
        .trim();
  }

  /// Chỉ có phần tóm tắt, phần chi tiết đang bị khóa.
  bool get hasDetail =>
      !isLocked &&
      (explanation.isNotEmpty ||
          characterInsight.isNotEmpty ||
          careerInsight.isNotEmpty ||
          loveInsight.isNotEmpty);
}

/// Mức tốt/xấu rút gọn để chọn màu nhãn; máy chủ không công bố danh sách giá
/// trị nên đoán theo từ khoá và rơi về [neutral].
enum PalmMoleTier { good, caution, neutral }

PalmMoleTier palmMoleTierOf(String tier) {
  final text = tier.toLowerCase();
  if (text.isEmpty) return PalmMoleTier.neutral;
  if (RegExp(r'cat|cát|good|auspic|lucky|tot|tốt|vượng').hasMatch(text)) {
    return PalmMoleTier.good;
  }
  if (RegExp(r'hung|caution|warn|luu|lưu|bad|xấu|xau').hasMatch(text)) {
    return PalmMoleTier.caution;
  }
  return PalmMoleTier.neutral;
}

/// Kết quả luận giải cả nhóm nốt ruồi của một lần quét.
@immutable
class PalmMoleAnalysis {
  const PalmMoleAnalysis({
    required this.handSide,
    required this.overall,
    required this.narrative,
    required this.disclaimer,
    required this.isUnlockedAll,
    required this.items,
  });

  /// `null` khi không có nốt nào (dữ liệu trống hoặc đã xoá).
  static PalmMoleAnalysis? tryParse(Object? raw) {
    final json = jsonMap(raw);
    final items = jsonMaps(json['items']).map(PalmMoleItem.fromJson).toList();
    if (items.isEmpty) return null;
    return PalmMoleAnalysis(
      handSide: PalmHand.tryParse(json['hand_side']),
      overall: jsonString(json['overall_synthesis']),
      narrative: jsonString(json['holistic_narrative']),
      disclaimer: jsonString(json['medical_disclaimer_plain']),
      isUnlockedAll: jsonBool(json['is_unlocked_all'], true),
      items: items,
    );
  }

  final PalmHand? handSide;
  final String overall;
  final String narrative;
  final String disclaimer;
  final bool isUnlockedAll;
  final List<PalmMoleItem> items;

  bool get hasLocked => !isUnlockedAll || items.any((i) => i.isLocked);
}
