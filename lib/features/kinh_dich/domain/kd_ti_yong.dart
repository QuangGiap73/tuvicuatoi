import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'kd_trigram.dart';

/// Quan hệ ngũ hành giữa Thể và Dụng ở một giai đoạn (Mai Hoa Dịch Số). Mã là
/// giá trị `relation` của máy chủ. Lời giải nghĩa do Claude soạn lại cho dễ
/// hiểu, **cần người rành Kinh Dịch duyệt**.
enum KdTiYongRelation {
  dungSinhThe(
    'DUNG_SINH_THE',
    'Dụng sinh Thể',
    'Việc đang nuôi dưỡng bạn: được giúp sức, thuận lợi.',
  ),
  tyHoa(
    'TY_HOA',
    'Tỷ hòa',
    'Thể và Dụng cùng hành: hòa hợp, ổn định, ít xung đột.',
  ),
  theKhacDung(
    'THE_KHAC_DUNG',
    'Thể khắc Dụng',
    'Bạn chế ngự được việc, nhưng phải bỏ nhiều sức.',
  ),
  theSinhDung(
    'THE_SINH_DUNG',
    'Thể sinh Dụng',
    'Bạn hao sức nuôi việc: dễ tốn kém, thiệt thòi.',
  ),
  dungKhacThe(
    'DUNG_KHAC_THE',
    'Dụng khắc Thể',
    'Việc áp chế bạn: nhiều trở ngại, cần thận trọng.',
  );

  const KdTiYongRelation(this.code, this.label, this.meaning);

  final String code;
  final String label;
  final String meaning;

  /// `null` nếu máy chủ trả mã mới chưa biết (khi đó hiện nguyên mã).
  static KdTiYongRelation? byCode(String code) {
    for (final r in values) {
      if (r.code == code) return r;
    }
    return null;
  }
}

/// Sắc thái của một kết luận, theo dấu của điểm số.
enum KdFortuneTone { good, neutral, bad }

/// Một giai đoạn của sự việc: Dụng của giai đoạn đó đặt cạnh Thể.
@immutable
class KdTiYongStage {
  const KdTiYongStage({
    required this.key,
    required this.relation,
    required this.fortune,
    required this.score,
    this.targetTrigram,
    this.targetElement = '',
    this.targetStrength = '',
  });

  factory KdTiYongStage.fromJson(String key, Map<String, dynamic> json) =>
      KdTiYongStage(
        key: key,
        relation: jsonString(json['relation']),
        fortune: jsonString(json['fortune']),
        score: jsonDouble(json['score']),
        targetTrigram: KdTrigram.byId(jsonIntOrNull(json['targetTrigram'])),
        targetElement: jsonString(json['targetElement']),
        targetStrength: jsonString(json['targetStrength']),
      );

  /// `benStage`, `hoLowerStage`, `hoUpperStage`, `bianStage`.
  final String key;

  /// Mã quan hệ của máy chủ, xem [KdTiYongRelation].
  final String relation;

  /// "Tiểu Cát", "Đại Cát"…
  final String fortune;
  final double score;

  /// Quái đóng vai Dụng ở giai đoạn này, hành và độ vượng suy của nó.
  final KdTrigram? targetTrigram;
  final String targetElement;
  final String targetStrength;

  KdTiYongRelation? get relationInfo => KdTiYongRelation.byCode(relation);

  KdFortuneTone get tone => score > 0
      ? KdFortuneTone.good
      : score < 0
      ? KdFortuneTone.bad
      : KdFortuneTone.neutral;

  /// Tên giai đoạn cho người đọc.
  String get title => switch (key) {
    'benStage' => 'Đầu sự · Bản quái',
    'hoLowerStage' => 'Giữa chừng · Hỗ hạ quái',
    'hoUpperStage' => 'Giữa chừng · Hỗ thượng quái',
    'bianStage' => 'Kết cục · Biến quái',
    _ => key,
  };
}

/// Phân tích Thể – Dụng (Mai Hoa): Thể là quái không có hào động (bản thân),
/// Dụng là quái có hào động (sự việc). Chỉ áp dụng khi hào động nằm gọn trong
/// một quái; quẻ tĩnh hoặc cả hai quái đều động thì máy chủ báo [reason].
@immutable
class KdTiYong {
  const KdTiYong({
    required this.applicable,
    this.reason = '',
    this.tiTrigram,
    this.tiElement = '',
    this.tiStrength = '',
    this.yongTrigram,
    this.yongElement = '',
    this.yongStrength = '',
    this.stages = const [],
  });

  factory KdTiYong.fromJson(Map<String, dynamic> json) => KdTiYong(
    applicable: jsonBool(json['applicable']),
    reason: jsonString(json['reason']),
    tiTrigram: KdTrigram.byId(jsonIntOrNull(json['tiTrigram'])),
    tiElement: jsonString(json['tiElement']),
    tiStrength: jsonString(json['tiStrength']),
    yongTrigram: KdTrigram.byId(jsonIntOrNull(json['yongTrigram'])),
    yongElement: jsonString(json['yongElement']),
    yongStrength: jsonString(json['yongStrength']),
    stages: [
      for (final key in const [
        'benStage',
        'hoLowerStage',
        'hoUpperStage',
        'bianStage',
      ])
        if (json[key] is Map) KdTiYongStage.fromJson(key, jsonMap(json[key])),
    ],
  );

  final bool applicable;

  /// Lý do khi không áp dụng.
  final String reason;

  final KdTrigram? tiTrigram;
  final String tiElement;
  final String tiStrength;
  final KdTrigram? yongTrigram;
  final String yongElement;
  final String yongStrength;
  final List<KdTiYongStage> stages;

  /// Đủ dữ liệu để vẽ thẻ Thể – Dụng.
  bool get canShow =>
      applicable &&
      tiTrigram != null &&
      yongTrigram != null &&
      stages.isNotEmpty;

  /// Câu tóm tắt "đầu sự … → kết cục …"; rỗng nếu chưa đủ giai đoạn.
  String get journey {
    if (stages.length < 2) return '';
    return '${stages.first.fortune} lúc đầu, ${stages.last.fortune} lúc kết.';
  }
}
